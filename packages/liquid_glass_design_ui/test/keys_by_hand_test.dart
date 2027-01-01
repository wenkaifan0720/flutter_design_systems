import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// What the keys do to a slider, a stepper, tags, a tree and a time with a Mac's
// sizes, from left to right and from right to left. AppKit's own controls do the
// same (macOS 27.3) unless a line says otherwise.
void main() {
  Future<Map<String, Object?>> tried(WidgetTester t, TextDirection way) async {
    await ready(t, size: const Size(900, 900));
    var much = 5.0,
        count = 5.0,
        time = DateTime(2026, 11, 18, 9, 30),
        tags = ['Ash', 'Oak', 'Elm'];
    final walks = RawTreeController<String>(
      roots: const ['Trees', 'Hills'],
      childrenOf: (name) => name == 'Trees' ? const ['Ash tree'] : const [],
    );
    addTearDown(walks.dispose);
    late StateSetter change;
    await t.pumpWidget(
      GlassApp(
        device: GlassDevice.desktop,
        home: Directionality(
          textDirection: way,
          child: StatefulBuilder(
            builder: (context, set) {
              change = set;
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  GlassSlider(
                    value: much,
                    max: 10,
                    onChanged: (to) => set(() => much = to),
                    semanticLabel: 'Weight',
                  ),
                  Align(
                    child: GlassStepper(
                      value: count,
                      max: 10,
                      onChanged: (to) => set(() => count = to),
                      semanticLabel: 'Count',
                    ),
                  ),
                  GlassTagInput<String>(
                    values: tags,
                    onChanged: (to) => set(() => tags = to),
                    semanticLabel: 'Tags',
                  ),
                  GlassTree<String>(
                    controller: walks,
                    labelOf: (name) => name,
                    semanticLabel: 'Walks',
                  ),
                  // Last: after it Flutter's own test keyboard of a Mac sends
                  // the keys of the next field to this one.
                  Align(
                    child: GlassDatePicker(
                      mode: GlassDatePickerMode.time,
                      value: time,
                      onChanged: (to) => set(() => time = to),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                      semanticLabel: 'Time',
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    Future<void> tabTo<W extends Widget>() async {
      bool there() =>
          FocusManager.instance.primaryFocus?.context
              ?.findAncestorWidgetOfExactType<W>() !=
          null;
      for (var i = 0; i < 30 && !there(); i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
      }
      expect(there(), true, reason: '$W');
    }

    Future<String> after(
      List<LogicalKeyboardKey> keys,
      Object Function() now, {
      VoidCallback? first,
    }) async {
      final all = <Object>[];
      for (final key in keys) {
        if (first != null) {
          change(first);
          await t.pumpAndSettle();
        }
        await t.sendKeyEvent(key);
        await t.pumpAndSettle();
        all.add(now());
      }
      return all.join(', ');
    }

    const left = LogicalKeyboardKey.arrowLeft,
        right = LogicalKeyboardKey.arrowRight,
        up = LogicalKeyboardKey.arrowUp,
        down = LogicalKeyboardKey.arrowDown,
        tab = LogicalKeyboardKey.tab,
        back = LogicalKeyboardKey.backspace;
    final got = <String, Object?>{};
    await tabTo<GlassSlider>();
    got['a slider at 5: Right, Left, Up, Down'] = await after(
      [right, left, up, down],
      () => much,
      first: () => much = 5,
    );
    got['Page Up, Page Down, Home, End'] = await after(
      [
        LogicalKeyboardKey.pageUp,
        LogicalKeyboardKey.pageDown,
        LogicalKeyboardKey.home,
        LogicalKeyboardKey.end,
      ],
      () => much,
      first: () => much = 5,
    );
    await tabTo<GlassStepper>();
    got['a stepper at 5: Up, Down, Right, Left'] = await after(
      [up, down, right, left],
      () => count,
      first: () => count = 5,
    );
    await tabTo<GlassTagInput<String>>();
    got['Backspace after three tags, twice'] = await after([
      back,
      back,
    ], () => tags);
    await tabTo<GlassTree<String>>();
    String rows() => [
      for (final name in ['Trees', 'Ash tree', 'Hills'])
        if (find.text(name).evaluate().isNotEmpty) name,
    ].join(' ');
    got['a tree: the arrow in reading direction'] = await after([
      way == TextDirection.ltr ? right : left,
    ], rows);
    got['and the other'] = await after([
      way == TextDirection.ltr ? left : right,
    ], rows);
    await tabTo<GlassDatePicker>();
    got['a time of 9:30: Up, Tab, Up, Tab, Up'] = await after([
      up,
      tab,
      up,
      tab,
      up,
    ], () => '${time.hour}:${time.minute}');
    return got;
  }

  for (final way in TextDirection.values) {
    testWidgets(
      'a Mac, ${way.name}',
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      (t) async {
        final ltr = way == TextDirection.ltr;
        expect(await tried(t, way), {
          'a slider at 5: Right, Left, Up, Down': ltr
              ? '5.5, 4.5, 5.5, 4.5'
              : '4.5, 5.5, 5.5, 4.5',
          // AppKit's goes to an end with Page Up and Page Down, and nowhere with
          // Home and End.
          'Page Up, Page Down, Home, End': '6.0, 4.0, 0.0, 10.0',
          // AppKit's takes Up and Down alone.
          'a stepper at 5: Up, Down, Right, Left': ltr
              ? '6.0, 4.0, 6.0, 4.0'
              : '6.0, 4.0, 4.0, 6.0',
          'Backspace after three tags, twice': '[Ash, Oak], [Ash]',
          'a tree: the arrow in reading direction': 'Trees Ash tree Hills',
          'and the other': 'Trees Hills',
          'a time of 9:30: Up, Tab, Up, Tab, Up':
              '10:30, 10:30, 10:31, 10:31, 22:31',
        });
      },
    );
  }
}
