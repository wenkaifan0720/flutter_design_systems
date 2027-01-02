import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A text of several lines and a slider without a knob under the mouse, and the columns as the window gets narrow and wide again, with a Mac's sizes
// and an iPad's: what each does, side by side.
void main() {
  Future<Map<String, Object?>> tried(WidgetTester t, GlassDevice device) async {
    await ready(t, size: const Size(900, 600));
    const words = 'One two three.\nFour five six seven.\nLast';
    final text = TextEditingController(text: words);
    addTearDown(text.dispose);
    var much = 5.0;
    Widget app(Widget home) => GlassApp(device: device, home: home);
    await t.pumpWidget(
      app(
        StatefulBuilder(
          builder: (context, set) => Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              children: [
                GlassTextField(controller: text, maxLines: 6),
                const SizedBox(height: 40),
                GlassSlider(
                  value: much,
                  max: 10,
                  showThumb: false,
                  onChanged: (to) => set(() => much = to),
                  semanticLabel: 'Weight',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final got = <String, Object?>{};
    String chosen() => text.selection.isValid
        ? text.selection.textInside(text.text).replaceAll('\n', '|')
        : 'nothing';
    Offset letter(int i) {
      final line = t
          .state<EditableTextState>(find.byType(EditableText))
          .renderEditable;
      return line.localToGlobal(
        line.getLocalRectForCaret(TextPosition(offset: i)).center,
      );
    }

    Future<void> clicks(Offset at, int n) async {
      for (var i = 0; i < n; i++) {
        final mouse = await t.startGesture(at, kind: PointerDeviceKind.mouse);
        await t.pump(const Duration(milliseconds: 40));
        await mouse.up();
        await t.pump(const Duration(milliseconds: 60));
      }
    }

    for (final n in [1, 2, 3, 4]) {
      await clicks(letter(21), n);
      got['$n clicks in the second line choose'] = chosen();
      await t.pump(const Duration(seconds: 1));
    }
    await clicks(letter(5), 1);
    final twice = await t.startGesture(
      letter(5),
      kind: PointerDeviceKind.mouse,
    );
    for (final to in [8, 12, 21]) {
      await twice.moveTo(letter(to));
      await t.pump(const Duration(milliseconds: 20));
    }
    await twice.up();
    got['two clicks, the second dragged into the next line'] = chosen();
    await t.pump(const Duration(seconds: 1));
    await clicks(letter(5), 1);
    await t.pump(const Duration(seconds: 1));
    final held = await t.startGesture(letter(5), kind: PointerDeviceKind.mouse);
    await t.pump(const Duration(milliseconds: 1500));
    got['a click held for 1.5 s chooses'] = chosen();
    await held.up();
    await t.pumpAndSettle();

    final line = t.getRect(find.byType(GlassSlider));
    Offset part(double of) =>
        Offset(line.left + line.width * of, line.center.dy);
    final press = await t.startGesture(
      part(.25),
      kind: PointerDeviceKind.mouse,
    );
    await t.pump();
    final down = much.toStringAsFixed(1);
    await press.up();
    await t.pumpAndSettle();
    got['a slider without a knob, pressed at a quarter, let go'] =
        '$down, ${much.toStringAsFixed(1)}';
    final drag = await t.startGesture(part(.25), kind: PointerDeviceKind.mouse);
    await drag.moveTo(part(.5));
    await drag.moveTo(part(.75));
    await drag.up();
    await t.pumpAndSettle();
    got['dragged on to three quarters'] = much.toStringAsFixed(1);

    // The columns that are seen, by the window's width.
    Widget rows(String name) => ListView(
      padding: const EdgeInsets.only(top: 80),
      children: [for (var i = 0; i < 9; i++) Text('$name $i')],
    );
    final columns = app(
      GlassSplitView(
        sidebar: GlassSidebar<int>(
          title: const Text('Places'),
          value: 0,
          onChanged: (_) {},
          sections: const [
            GlassSidebarSection(
              items: [
                GlassSidebarItem(
                  value: 0,
                  icon: SizedBox.square(dimension: 16),
                  label: Text('Coast'),
                ),
              ],
            ),
          ],
        ),
        content: rows('list'),
        detail: rows('page'),
      ),
    );
    await t.pumpWidget(const SizedBox());
    bool shows(String words) =>
        find.text(words).hitTestable().evaluate().isNotEmpty;
    Future<String> at(double width, double height) async {
      t.view.physicalSize = Size(width, height);
      await t.pumpWidget(columns);
      await t.pumpAndSettle();
      final page = shows('page 1')
          ? t
                .getSize(
                  find
                      .ancestor(
                        of: find.text('page 1'),
                        matching: find.byType(ListView),
                      )
                      .first,
                )
                .width
                .round()
          : null;
      return [
        if (shows('Coast')) 'sidebar',
        if (shows('list 1')) 'list',
        if (page != null) 'page $page',
      ].join(' ');
    }

    for (final width in [1280.0, 1000.0, 804.0, 803.0, 640.0, 560.0]) {
      got['window ${width.round()} wide'] = await at(width, 600);
    }
    got['wide again'] = await at(1280, 600);
    got['as high as wide and more'] = await at(1000, 1100);
    Future<void> click(String label) async {
      await t.tap(find.bySemanticsLabel(label).first);
      await t.pumpAndSettle();
    }

    if (device == GlassDevice.desktop) {
      await click('Hide Sidebar');
      final hidden = [
        for (final width in [1000.0, 780.0, 1280.0]) await at(width, 600),
      ];
      got['hidden by hand, then narrow and wide'] = hidden.join(', ');
      await click('Show Sidebar');
      got['shown again'] = await at(1280, 600);
      await at(780, 600);
      await click('Show Sidebar');
      final shown = [
        for (final width in [780.0, 760.0, 1280.0, 780.0]) await at(width, 600),
      ];
      got['shown by hand where it is narrow, then wide and narrow'] = shown
          .join(', ');
    }
    return got;
  }

  // Three clicks take the break at the paragraph's end along, and a second one dragged goes on by words, as in an NSTextView; a click on a slider
  // without a knob takes the value there at once, as SwiftUI's. A Mac's sidebar folds by itself once its columns no longer fit
  // (NSSplitViewController), and comes back.
  const words = {
    '1 clicks in the second line choose': '',
    '2 clicks in the second line choose': 'five',
    '3 clicks in the second line choose': 'Four five six seven.|',
    '4 clicks in the second line choose': 'Four five six seven.|',
    'two clicks, the second dragged into the next line': 'two three.|Four five',
    'a click held for 1.5 s chooses': '',
  };
  testWidgets(
    "with a Mac's sizes",
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    (t) async => expect(await tried(t, GlassDevice.desktop), {
      ...words,
      'a slider without a knob, pressed at a quarter, let go': '2.4, 2.4',
      'dragged on to three quarters': '7.6',
      'window 1280 wide': 'sidebar list page 720',
      'window 1000 wide': 'sidebar list page 440',
      'window 804 wide': 'sidebar list page 320',
      'window 803 wide': 'list page 463',
      'window 640 wide': 'list page 300',
      'window 560 wide': 'page 560',
      'wide again': 'sidebar list page 720',
      'as high as wide and more': 'sidebar list page 440',
      'hidden by hand, then narrow and wide':
          'list page 660, list page 440, list page 940',
      'shown again': 'sidebar list page 720',
      'shown by hand where it is narrow, then wide and narrow':
          'sidebar list page 296, sidebar list page 276, '
          'sidebar list page 720, list page 440',
    }),
  );

  testWidgets(
    "with an iPad's sizes",
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (t) async => expect(await tried(t, GlassDevice.mobile), {
      ...words,
      'a slider without a knob, pressed at a quarter, let go': '5.0, 5.0',
      'dragged on to three quarters': '9.9',
      'window 1280 wide': 'sidebar list page 660',
      'window 1000 wide': 'sidebar list page 380',
      'window 804 wide': 'list page 464',
      'window 803 wide': 'list page 463',
      'window 640 wide': 'page 640',
      'window 560 wide': 'page 560',
      'wide again': 'sidebar list page 660',
      'as high as wide and more': 'list page 660',
    }),
  );

  testWidgets(
    "a sidebar and a page with a Mac's sizes stand side by side from 600 points",
    (t) async {
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      for (final (width, shown) in [(600.0, true), (599.0, false)]) {
        t.view.physicalSize = Size(width, 600);
        await t.pumpWidget(
          GlassApp(
            device: GlassDevice.desktop,
            home: GlassSplitView(
              sidebar: GlassSidebar<int>(
                title: const Text('Places'),
                value: 0,
                onChanged: (_) {},
                sections: const [
                  GlassSidebarSection(
                    items: [
                      GlassSidebarItem(
                        value: 0,
                        icon: SizedBox.square(dimension: 16),
                        label: Text('Coast'),
                      ),
                    ],
                  ),
                ],
              ),
              detail: const Align(
                alignment: Alignment.centerRight,
                child: Text('Page'),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(
          find.text('Coast').hitTestable(),
          shown ? findsOneWidget : findsNothing,
          reason: '$width wide',
        );
        expect(find.text('Page').hitTestable(), findsOneWidget);
      }
    },
  );
}
