import 'package:flutter/gestures.dart'
    show PointerDeviceKind, PointerScrollEvent, kSecondaryButton;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A button's menu, a list's menus and a menu of values on one page, by the mouse and the keys, with a Mac's sizes and an iPad's: what each
// does, side by side.
void main() {
  SceneBinding.instance;
  Future<Map<String, Object?>> tried(WidgetTester t, GlassDevice device) async {
    await ready(t, size: const Size(1100, 800));
    final told = <String>[], scroll = ScrollController();
    addTearDown(scroll.dispose);
    var sort = 'Date', grid = true;
    GlassMenuItem does(String label) =>
        GlassMenuItem(label: label, onPressed: () => told.add(label));
    await t.pumpWidget(
      GlassApp(
        device: device,
        home: StatefulBuilder(
          builder: (context, set) => ListView(
            controller: scroll,
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  GlassMenu(
                    semanticLabel: 'More',
                    items: [
                      GlassMenuItem(
                        label: 'Filters',
                        subtitle: 'Three are on',
                        onPressed: () => told.add('Filters'),
                      ),
                      GlassMenuItem(
                        label: 'Grid',
                        checked: grid,
                        onPressed: () => set(() => grid = !grid),
                      ),
                      GlassMenuItem.submenu(
                        label: 'Share',
                        items: [does('Mail'), does('Messages')],
                      ),
                      GlassMenuItem(
                        label: 'Delete',
                        isDestructiveAction: true,
                        onPressed: () => told.add('Delete'),
                      ),
                    ],
                    child: const SizedBox.square(
                      dimension: 44,
                      child: Text('…'),
                    ),
                  ),
                  const SizedBox(width: 300),
                  GlassMenuPicker<String>(
                    value: sort,
                    options: const ['Name', 'Date', 'Size'],
                    onChanged: (v) => set(() => sort = v),
                  ),
                  const SizedBox(width: 200),
                  GlassButton(
                    onPressed: () => told.add('Send'),
                    child: const Text('Send'),
                  ),
                ],
              ),
              const SizedBox(height: 200),
              GlassContextMenu(
                items: [does('New Folder')],
                child: ColoredBox(
                  color: const Color(0xFFF2F2F7),
                  child: Column(
                    children: [
                      for (final file in ['Map', 'Notes'])
                        GlassContextMenu(
                          items: [does('Open $file'), does('Rename $file')],
                          child: GlassListRow(
                            title: Text(file),
                            onTap: () => told.add('row $file'),
                          ),
                        ),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final got = <String, Object?>{};
    List<String> open() => [
      for (final row in [
        'Filters',
        'Grid',
        'Share',
        'Delete',
        'Mail',
        'Messages',
        'Name',
        'Size',
        'New Folder',
        'Open Map',
        'Rename Map',
        'Open Notes',
        'Rename Notes',
      ])
        if (find.text(row).evaluate().isNotEmpty) row,
    ];
    Future<void> key(LogicalKeyboardKey key) async {
      await t.sendKeyEvent(key);
      await t.pumpAndSettle();
    }

    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(1, 799));
    Future<void> click(Offset at, {int buttons = 1}) async {
      await mouse.moveTo(at);
      await t.pump();
      final press = await t.startGesture(
        at,
        kind: PointerDeviceKind.mouse,
        buttons: buttons,
      );
      await t.pump(const Duration(milliseconds: 60));
      await press.up();
      await t.pumpAndSettle();
    }

    // By the keys.
    await key(LogicalKeyboardKey.tab);
    await key(LogicalKeyboardKey.space);
    got['Space on the button'] = open();
    final tops = [
      for (final row in ['Filters', 'Grid', 'Share', 'Delete'])
        t.getRect(find.text(row)).top,
    ];
    got['from row to row'] = [
      for (var i = 1; i < 4; i++) (tops[i] - tops[i - 1]).round(),
    ];
    got['its second line'] = find.text('Three are on').evaluate().length;
    await key(LogicalKeyboardKey.arrowDown);
    await key(LogicalKeyboardKey.enter);
    got['Down and Return on the row with a tick'] = '$grid, ${open()}';
    await key(LogicalKeyboardKey.enter);
    await key(LogicalKeyboardKey.arrowUp);
    await key(LogicalKeyboardKey.enter);
    got['Return, Up and Return'] = '$told';
    told.clear();
    await key(LogicalKeyboardKey.space);
    for (var i = 0; i < 2; i++) {
      await key(LogicalKeyboardKey.arrowDown);
    }
    await key(LogicalKeyboardKey.arrowRight);
    got['Right on the row with more'] = open();
    await key(LogicalKeyboardKey.escape);
    got['Escape'] = open();
    await key(LogicalKeyboardKey.escape);
    got['and once more'] = open();

    // By the mouse.
    final more = t.getCenter(find.byType(GlassMenu).first);
    await click(more);
    got['a click'] = open().length;
    got['its red row is red'] =
        t.widget<Text>(find.text('Delete')).style?.color?.r == 1;
    await click(t.getCenter(find.text('Share')));
    got['a click on the row with more'] = open();
    await click(t.getCenter(find.text('Send')));
    got['a click on a button beside it'] = '${open()}, $told';
    await click(t.getCenter(find.text('Send')));
    got['and once more there'] = '${open()}, $told';
    await click(more);
    await click(more);
    got['a click on its button'] = open();

    await click(t.getCenter(find.text('Date')));
    got['a click on the values'] = open();
    await key(LogicalKeyboardKey.enter);
    got['Return at once'] = '$sort, ${open()}';

    await key(LogicalKeyboardKey.escape);
    told.clear();
    final map = t.getCenter(find.text('Map'));
    await click(map, buttons: kSecondaryButton);
    got['a right click on a row'] = open();
    await click(const Offset(1000, 780));
    await click(
      t.getRect(find.text('Notes')).bottomLeft + const Offset(20, 80),
      buttons: kSecondaryButton,
    );
    got['a right click under the rows'] = '${open()}, $told';
    await key(LogicalKeyboardKey.escape);

    await click(more);
    await t.sendEventToBinding(
      const PointerScrollEvent(
        position: Offset(900, 700),
        scrollDelta: Offset(0, 120),
      ),
    );
    await t.pumpAndSettle();
    got['a wheel over the page with a menu open'] =
        '${open().length}, ${scroll.offset}';
    return got;
  }

  testWidgets(
    "with a Mac's sizes",
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    (t) async => expect(await tried(t, GlassDevice.desktop), {
      'Space on the button': ['Filters', 'Grid', 'Share', 'Delete'],
      'from row to row': [37, 24, 24],
      'its second line': 1,
      'Down and Return on the row with a tick': 'false, []',
      // The keys stay at the first row, and Escape closes all of it.
      'Return, Up and Return': '[Filters]',
      'Right on the row with more': [
        'Filters',
        'Grid',
        'Share',
        'Delete',
        'Mail',
        'Messages',
      ],
      'Escape': <String>[],
      'and once more': <String>[],
      'a click': 4,
      // Apple names a red row for a phone and an iPad alone.
      'its red row is red': false,
      'a click on the row with more': [
        'Filters',
        'Grid',
        'Share',
        'Delete',
        'Mail',
        'Messages',
      ],
      // It closes the menu and presses nothing.
      'a click on a button beside it': '[], []',
      'and once more there': '[], [Send]',
      'a click on its button': <String>[],
      'a click on the values': ['Name', 'Size'],
      // The value chosen lies under the pointer, marked.
      'Return at once': 'Date, []',
      'a right click on a row': ['Open Map', 'Rename Map'],
      'a right click under the rows': '[New Folder], []',
      'a wheel over the page with a menu open': '4, 0.0',
    }),
  );

  testWidgets(
    "with an iPad's sizes",
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (t) async => expect(await tried(t, GlassDevice.mobile), {
      'Space on the button': ['Filters', 'Grid', 'Share', 'Delete'],
      'from row to row': [55, 38, 38],
      'its second line': 1,
      'Down and Return on the row with a tick': 'false, []',
      'Return, Up and Return': '[Delete]',
      'Right on the row with more': [
        'Filters',
        'Grid',
        'Share',
        'Delete',
        'Mail',
        'Messages',
      ],
      'Escape': ['Filters', 'Grid', 'Share', 'Delete'],
      'and once more': <String>[],
      'a click': 4,
      'its red row is red': true,
      'a click on the row with more': [
        'Filters',
        'Grid',
        'Share',
        'Delete',
        'Mail',
        'Messages',
      ],
      // It closes the menu and presses nothing.
      'a click on a button beside it': '[], []',
      'and once more there': '[], [Send]',
      'a click on its button': <String>[],
      'a click on the values': ['Name', 'Size'],
      // None is marked before a key or the pointer marks one.
      'Return at once': 'Date, [Name, Size]',
      'a right click on a row': ['Open Map', 'Rename Map'],
      'a right click under the rows': '[New Folder], []',
      'a wheel over the page with a menu open': '0, 120.0',
    }),
  );
}
