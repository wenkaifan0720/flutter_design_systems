// The commands of an app in a row: what is always under More, a button with a
// menu, shortcuts and tooltips, and on Windows the sizes of WinUI's CommandBar,
// AppBarButton and AppBarSeparator.
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/components/button/button.dart'
    show Fluent2ButtonBox;
import 'package:fluent2_design_ui/src/fluent2_design/components/menu/menu.dart'
    show Fluent2MenuRowSurface;
import 'package:fluent2_design_ui/src/fluent2_design/parts/menu_rows.dart'
    show Fluent2MenuLine;
import 'package:fluent2_design_ui/src/fluent2_design/parts/windows.dart'
    show Fluent2WinAccent, Fluent2WinColors;

final List<String> _did = [];

VoidCallback _does(String name) =>
    () => _did.add(name);

List<Fluent2ToolbarItem> _items({bool bold = false}) => [
  Fluent2ToolbarItem.menu(
    icon: const Fluent2Icon(Fluent2Icons.add),
    label: 'New',
    showLabel: true,
    entries: [
      RawMenuEntry(label: 'Folder', onPressed: _does('folder')),
      const RawMenuEntry.divider(),
      RawMenuEntry(
        label: 'Document',
        children: [RawMenuEntry(label: 'Plain', onPressed: _does('plain'))],
      ),
    ],
  ),
  const Fluent2ToolbarItem.divider(),
  Fluent2ToolbarItem.button(
    icon: const Fluent2Icon(Fluent2Icons.save),
    label: 'Save',
    shortcut: 'Ctrl+S',
    onPressed: _does('save'),
  ),
  Fluent2ToolbarItem.button(
    icon: const Fluent2Icon(Fluent2Icons.copy),
    label: 'Copy',
    onPressed: _does('copy'),
  ),
  Fluent2ToolbarItem.toggle(
    icon: const Fluent2Icon(Fluent2Icons.textBold),
    label: 'Bold',
    checked: bold,
    onChanged: (on) => _did.add('bold $on'),
  ),
  Fluent2ToolbarItem.button(
    icon: const Fluent2Icon(Fluent2Icons.share),
    label: 'Share',
    showLabel: true,
    onPressed: _does('share'),
  ),
];

final List<RawMenuEntry> _more = [
  RawMenuEntry(label: 'Print', shortcut: 'Ctrl+P', onPressed: _does('print')),
  RawMenuEntry(
    label: 'Sort by',
    children: [
      RawMenuEntry(
        label: 'Name',
        checked: true,
        isRadio: true,
        onPressed: _does('name'),
      ),
    ],
  ),
];

Future<void> _pump(
  WidgetTester tester,
  Widget toolbar, {
  Fluent2Device device = Fluent2Device.windows,
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  double width = 1000,
}) async {
  _did.clear();
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(1000, 600);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Fluent2App(
      device: device,
      brightness: brightness,
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(width: width, child: toolbar),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The background of the button with [icon].
Finder _button(IconData icon) => find.ancestor(
  of: find.byIcon(icon),
  matching: find.byType(Fluent2ButtonBox),
);

Finder get _moreButton => _button(Fluent2Icons.moreHorizontal);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder, kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();
}

List<String> _rows(WidgetTester tester) => [
  for (final row in tester.widgetList<Fluent2MenuRowSurface>(
    find.byType(Fluent2MenuRowSurface),
  ))
    row.label,
];

/// The tooltip under the mouse on [icon], or null.
Future<String?> _tip(WidgetTester tester, IconData icon) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(900, 590));
  await mouse.moveTo(tester.getCenter(_button(icon)));
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
  final bubble = find.byType(Fluent2TooltipBubble);
  final tip = bubble.evaluate().isEmpty
      ? null
      : tester.widget<Fluent2TooltipBubble>(bubble).message;
  await mouse.removePointer();
  await tester.pumpAndSettle();
  return tip;
}

void main() {
  setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.windows);
  void test(String name, Future<void> Function(WidgetTester tester) body) =>
      testWidgets(name, (tester) async {
        try {
          await body(tester);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });

  for (final device in Fluent2Device.values) {
    group('${device.name}:', () {
      test('what is always under More is there when everything fits', (
        tester,
      ) async {
        await _pump(
          tester,
          Fluent2Toolbar(items: _items(), moreEntries: _more),
          device: device,
        );
        expect(find.text('Share').hitTestable(), findsOne);
        await _tap(tester, _moreButton);
        expect(_rows(tester), ['Print', 'Sort by']);
        expect(find.byType(Fluent2MenuLine), findsNothing);
        expect(find.text('Ctrl+P'), findsOne);
        await _tap(tester, find.text('Print'));
        expect(_did, ['print']);

        await _tap(tester, _moreButton);
        await _tap(tester, find.text('Sort by'));
        final name = tester.widget<Fluent2MenuRowSurface>(
          find.ancestor(
            of: find.text('Name'),
            matching: find.byType(Fluent2MenuRowSurface),
          ),
        );
        expect((name.checked, name.radio), (true, true));
        await _tap(tester, find.text('Name'));
        expect(_did, ['print', 'name']);
      });

      test('without any, More is there only when something has no room', (
        tester,
      ) async {
        await _pump(tester, Fluent2Toolbar(items: _items()), device: device);
        expect(find.bySemanticsLabel('Save'), findsOne);
        expect(_moreButton.hitTestable(), findsNothing);
      });

      test('what has no room stands above it, past a line', (tester) async {
        await _pump(
          tester,
          Fluent2Toolbar(items: _items(bold: true), moreEntries: _more),
          device: device,
          width: 100,
        );
        await _tap(tester, _moreButton);
        expect(_rows(tester), [
          'New',
          'Save',
          'Copy',
          'Bold',
          'Share',
          'Print',
          'Sort by',
        ]);
        expect(find.byType(Fluent2MenuLine), findsNWidgets(2));
        expect(find.text('Ctrl+S'), findsOne);
        await _tap(tester, find.text('Bold'));
        expect(_did, ['bold false']);

        // A button with a menu has its menu beside it.
        await _tap(tester, _moreButton);
        await _tap(tester, find.text('New').last);
        await _tap(tester, find.text('Folder'));
        expect(_did, ['bold false', 'folder']);
      });
    });
  }

  test('a button opens its menu, and is out of use without entries', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      Fluent2Toolbar(
        items: [
          ..._items(),
          const Fluent2ToolbarItem.menu(
            icon: Fluent2Icon(Fluent2Icons.filter),
            label: 'Filter',
            entries: [],
          ),
        ],
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('New')),
      isSemantics(
        label: 'New',
        isButton: true,
        hasExpandedState: true,
        isExpanded: false,
      ),
    );
    await _tap(tester, find.text('New'));
    expect(_rows(tester), ['Folder', 'Document']);
    expect(find.byType(Fluent2MenuLine), findsOne);
    await _tap(tester, find.text('Document'));
    await _tap(tester, find.text('Plain'));
    expect(_did, ['plain']);

    expect(
      tester.getSemantics(find.bySemanticsLabel('Filter')),
      isSemantics(label: 'Filter', isButton: true, isEnabled: false),
    );
    await _tap(tester, _button(Fluent2Icons.filter));
    expect(find.byType(Fluent2MenuRowSurface), findsNothing);
    handle.dispose();
  });

  test('a column has More at its foot', (tester) async {
    await _pump(
      tester,
      Align(
        alignment: AlignmentDirectional.topStart,
        child: Fluent2Toolbar(
          vertical: true,
          items: _items().sublist(2, 5),
          moreEntries: _more,
        ),
      ),
    );
    expect(
      tester.getTopLeft(_moreButton).dy,
      greaterThan(tester.getBottomLeft(_button(Fluent2Icons.textBold)).dy),
    );
    await _tap(tester, _moreButton);
    await _tap(tester, find.text('Print'));
    expect(_did, ['print']);
  });

  group('tooltips:', () {
    test('a button without its label says it, with the shortcut', (
      tester,
    ) async {
      await _pump(
        tester,
        Fluent2Toolbar(
          moreEntries: _more,
          items: [
            ..._items(),
            Fluent2ToolbarItem.button(
              icon: const Fluent2Icon(Fluent2Icons.delete),
              label: 'Delete',
              showLabel: true,
              shortcut: 'Del',
              onPressed: () {},
            ),
            Fluent2ToolbarItem.button(
              icon: const Fluent2Icon(Fluent2Icons.print),
              label: 'Print',
              tooltip: 'Print all pages',
              shortcut: 'Ctrl+P',
              onPressed: () {},
            ),
          ],
        ),
      );
      expect(await _tip(tester, Fluent2Icons.copy), 'Copy');
      expect(await _tip(tester, Fluent2Icons.save), 'Save (Ctrl+S)');
      expect(await _tip(tester, Fluent2Icons.share), null);
      expect(await _tip(tester, Fluent2Icons.delete), 'Delete (Del)');
      expect(
        await _tip(tester, Fluent2Icons.print),
        'Print all pages (Ctrl+P)',
      );
      expect(await _tip(tester, Fluent2Icons.moreHorizontal), 'More');
    });

    test('toggles that belong together say theirs', (tester) async {
      for (final several in [false, true]) {
        await _pump(
          tester,
          Align(
            alignment: Alignment.center,
            child: Fluent2ToolbarToggleGroup<int>(
              semanticLabel: 'View',
              multiSelectionEnabled: several,
              selected: const {1},
              onSelectionChanged: (_) {},
              toggles: const [
                Fluent2ToolbarToggle(
                  1,
                  icon: Fluent2Icon(Fluent2Icons.copy),
                  label: 'Copies',
                ),
                Fluent2ToolbarToggle(
                  2,
                  icon: Fluent2Icon(Fluent2Icons.share),
                  label: 'Shared',
                  showLabel: true,
                ),
              ],
            ),
          ),
        );
        expect(await _tip(tester, Fluent2Icons.copyFilled), 'Copies');
        expect(await _tip(tester, Fluent2Icons.share), null);
      }
    });

    test('a screen reader hears the name and the shortcut once', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, Fluent2Toolbar(items: _items()));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Save')),
        isSemantics(label: 'Save', tooltip: 'Ctrl+S', isButton: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Copy')),
        isSemantics(label: 'Copy', tooltip: '', isButton: true),
      );
      handle.dispose();
    });
  });

  group('on Windows:', () {
    test('the bar and its buttons have the sizes of WinUI', (tester) async {
      await _pump(tester, Fluent2Toolbar(items: _items(), moreEntries: _more));
      expect(tester.getSize(find.byType(Fluent2Toolbar)).height, 48);
      final fresh = tester.getRect(_button(Fluent2Icons.add));
      expect(fresh.topLeft, const Offset(6, 6));
      expect(fresh.height, 36);

      // The line, 2 from the button before it and 4 from the one after.
      final save = tester.getRect(_button(Fluent2Icons.save));
      final line = tester.getRect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ColoredBox &&
              widget.color ==
                  Fluent2WinColors.of(
                    Fluent2Theme.of(tester.element(_button(Fluent2Icons.save))),
                  ).dividerStrokeColorDefault,
        ),
      );
      expect(line, Rect.fromLTWH(fresh.right + 4, 8, 1, 32));
      expect(save.left, line.right + 4);

      expect(save.size, const Size(36, 36));
      expect(tester.getRect(_button(Fluent2Icons.copy)).left, save.right + 4);
      final more = tester.getRect(_moreButton);
      expect(more.size, const Size(36, 36));
      final share = tester.getRect(_button(Fluent2Icons.share));
      expect(more.left, share.right + 4);

      // An icon of 16, 10 from the edge and 8 from the words.
      final icon = tester.getRect(find.byIcon(Fluent2Icons.share));
      final words = tester.getRect(find.text('Share'));
      expect(icon.size, const Size(16, 16));
      expect(icon.left, share.left + 10);
      expect(words.left, icon.right + 8);
      expect(share.right, words.right + 10);
    });

    test('the small one is 40 tall, and right to left it begins at the right', (
      tester,
    ) async {
      await _pump(
        tester,
        Fluent2Toolbar(items: _items(), size: Fluent2ToolbarSize.small),
        direction: TextDirection.rtl,
      );
      expect(tester.getSize(find.byType(Fluent2Toolbar)).height, 40);
      final share = tester.getRect(_button(Fluent2Icons.share));
      final icon = tester.getRect(find.byIcon(Fluent2Icons.share));
      expect(tester.getRect(_button(Fluent2Icons.add)).right, 998);
      expect(icon.right, share.right - 10);
      expect(tester.getRect(find.text('Share')).right, icon.left - 8);
    });

    test('one that is on is filled with the accent', (tester) async {
      for (final brightness in Brightness.values) {
        await _pump(
          tester,
          Fluent2Toolbar(items: _items(bold: true)),
          brightness: brightness,
        );
        final on = _button(Fluent2Icons.textBoldFilled);
        final theme = Fluent2Theme.of(tester.element(on));
        expect(
          tester.widget<Fluent2ButtonBox>(on).colors.fill,
          Fluent2WinAccent.of(theme).fill,
        );
        await _pump(tester, Fluent2Toolbar(items: _items()));
        expect(
          tester
              .widget<Fluent2ButtonBox>(_button(Fluent2Icons.textBold))
              .colors
              .fill
              .a,
          0,
        );
      }
    });

    test('a button whose menu is open looks hovered', (tester) async {
      await _pump(tester, Fluent2Toolbar(items: _items()));
      Color fill() => tester
          .widget<Fluent2ButtonBox>(_button(Fluent2Icons.add))
          .colors
          .fill;
      expect(fill().a, 0);
      await _tap(tester, find.text('New'));
      final theme = Fluent2Theme.of(tester.element(_button(Fluent2Icons.add)));
      expect(fill(), Fluent2WinColors.of(theme).subtleFillColorSecondary);
    });
  });

  test('on the web the bar and its buttons stay as they are', (tester) async {
    await _pump(
      tester,
      Fluent2Toolbar(items: _items(), moreEntries: _more),
      device: Fluent2Device.web,
    );
    expect(tester.getSize(find.byType(Fluent2Toolbar)).height, 40);
    expect(tester.getSize(_button(Fluent2Icons.save)), const Size(32, 32));
    expect(tester.getSize(_moreButton), const Size(32, 32));
    expect(tester.getRect(_button(Fluent2Icons.add)).left, 8);
  });
}
