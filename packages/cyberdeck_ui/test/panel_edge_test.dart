// A panel that holds rows keeps its line on every side: a row's fill, which runs
// to the panel's sides, ends at the line and doesn't lie over it. Read back as
// pixels, with a line wide enough to find.

import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _line = BorderSide(color: Color(0xFF00C2A8), width: 4);

// Past the longest corner a panel is cut at.
const _corner = 16;

final _stage = GlobalKey();

// Cyberdeck letters some labels in capitals.
Finder _words(String said) => find.byWidgetPredicate(
  (w) =>
      w is RichText &&
      w.text.toPlainText().trim().toLowerCase() == said.toLowerCase(),
  description: 'the words "$said"',
);

typedef _Panel = ({
  Widget Function() part,
  Future<void> Function(WidgetTester tester) open,
  String row,
});

final _panels = <String, _Panel>{
  'menu': (
    part: () => CyberdeckMenu(
      semanticLabel: 'Project',
      items: [
        CyberdeckMenuItem(label: const Text('Open studio'), onPressed: () {}),
        CyberdeckMenuItem(label: const Text('Field guide'), onPressed: () {}),
      ],
      anchorBuilder: (_, anchor) => CyberdeckButton(
        onPressed: anchor.toggle,
        child: const Text('Project'),
      ),
    ),
    open: (tester) => tester.tap(find.byType(CyberdeckButton)),
    row: 'Open studio',
  ),
  'context menu': (
    part: () => CyberdeckContextMenu(
      entries: [
        RawMenuEntry(label: 'Copy', onPressed: () {}),
        RawMenuEntry(label: 'Remove', onPressed: () {}),
      ],
      child: const Text('Hold me'),
    ),
    open: (tester) => tester.longPress(find.text('Hold me')),
    row: 'Copy',
  ),
  'select': (
    part: () => CyberdeckSelect<String>(
      labelText: 'Project',
      value: null,
      items: const [
        CyberdeckSelectItem(value: 'Open studio', label: Text('Open studio')),
        CyberdeckSelectItem(value: 'Field guide', label: Text('Field guide')),
      ],
      onChanged: (_) {},
    ),
    open: (tester) => tester.tap(find.byType(CyberdeckSelect<String>)),
    row: 'Open studio',
  ),
  'combobox': (
    part: () => CyberdeckCombobox<String>(
      labelText: 'Project',
      options: const ['Open studio', 'Field guide'],
      onSelected: (_) {},
    ),
    open: (tester) => tester.tap(find.byType(EditableText)),
    row: 'Open studio',
  ),
  'split button': (
    part: () => CyberdeckSplitButton(
      label: const Text('Export'),
      onPressed: () {},
      actions: [
        RawSplitAction(label: 'As a PDF', onPressed: () {}),
        RawSplitAction(label: 'As plain text', onPressed: () {}),
      ],
    ),
    open: (tester) => tester.tap(find.byType(RawButton).last),
    row: 'As a PDF',
  ),
  'menu bar': (
    part: () => CyberdeckMenuBar(
      menus: [
        RawMenuEntry(
          label: 'File',
          children: [
            RawMenuEntry(label: 'New task', onPressed: () {}),
            RawMenuEntry(label: 'Close', onPressed: () {}),
          ],
        ),
      ],
    ),
    open: (tester) => tester.tap(_words('File')),
    row: 'New task',
  ),
  'mentions': (
    part: () {
      final words = RawMentionsController();
      addTearDown(words.dispose);
      return CyberdeckMentions(
        triggers: const [
          RawMentionTrigger(
            '@',
            options: [RawMentionOption('@Ada'), RawMentionOption('@Bo')],
          ),
        ],
        child: CyberdeckTextField(labelText: 'Message', controller: words),
      );
    },
    open: (tester) => tester.enterText(find.byType(EditableText), '@'),
    row: '@Ada',
  ),
};

/// Whether every pixel down each side of the open panel is the line's.
Future<void> _expectLined(WidgetTester tester) async {
  final frame = find.byWidgetPredicate(
    (w) => switch (w) {
      DecoratedBox(
        decoration: ShapeDecoration(shape: OutlinedBorder(:final side)),
      ) =>
        side == _line,
      _ => false,
    },
  );
  expect(frame, findsOneWidget);
  final box = tester.getRect(frame);
  final image = await tester.runAsync(() async {
    final stage =
        _stage.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final picture = await stage.toImage();
    final bytes = await picture.toByteData();
    final width = picture.width;
    picture.dispose();
    return (bytes: bytes!, width: width);
  });
  Color at(int x, int y) {
    final i = (y * image!.width + x) * 4;
    final b = image.bytes;
    return Color.fromARGB(
      b.getUint8(i + 3),
      b.getUint8(i),
      b.getUint8(i + 1),
      b.getUint8(i + 2),
    );
  }

  for (final (side, x) in [
    ('start', box.left.ceil() + 1),
    ('end', box.right.floor() - 2),
  ]) {
    final covered = [
      for (
        var y = box.top.ceil() + _corner;
        y < box.bottom.floor() - _corner;
        y++
      )
        if (at(x, y) != _line.color) y,
    ];
    expect(covered, isEmpty, reason: 'the line at the $side');
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget part,
  Brightness brightness,
) => tester.pumpWidget(
  RepaintBoundary(
    key: _stage,
    child: CyberdeckApp(
      brightness: brightness,
      theme: CyberdeckThemeData.light().copyWith(
        menuStyle: const CyberdeckStyle(side: WidgetStatePropertyAll(_line)),
      ),
      darkTheme: CyberdeckThemeData.dark().copyWith(
        menuStyle: const CyberdeckStyle(side: WidgetStatePropertyAll(_line)),
      ),
      home: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SizedBox(width: 300, child: part),
        ),
      ),
    ),
  ),
);

void main() {
  for (final MapEntry(key: name, value: panel) in _panels.entries) {
    for (final brightness in Brightness.values) {
      testWidgets('an open $name has its line down both sides, '
          '${brightness.name}', (tester) async {
        tester.view.physicalSize = const Size(400, 700);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await _pump(tester, panel.part(), brightness);
        await tester.pumpAndSettle();
        await panel.open(tester);
        await tester.pumpAndSettle();
        await _expectLined(tester);

        // The row under the pointer too, in its lit fill.
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(_words(panel.row).last));
        await tester.pumpAndSettle();
        await _expectLined(tester);
      });
    }
  }

  testWidgets('the menu of a chosen text has its line down both sides', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final words = TextEditingController(text: 'Select some words here');
    addTearDown(words.dispose);
    await _pump(
      tester,
      CyberdeckTextField(controller: words, labelText: 'Note'),
      Brightness.light,
    );
    await tester.pumpAndSettle();
    final press = await tester.startGesture(
      tester.getCenter(find.byType(EditableText)),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await press.up();
    await tester.pumpAndSettle();
    await _expectLined(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
