// On Windows a submenu opens once the pointer has rested on its row, in each
// widget that has a menu.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

final List<RawMenuEntry> _entries = [
  RawMenuEntry(label: 'Open', onPressed: () {}),
  RawMenuEntry(
    label: 'Move to',
    children: [RawMenuEntry(label: 'Inbox', onPressed: () {})],
  ),
];

// Each menu, and the button of the mouse that opens it.
final Map<String, (Widget, int)> _menus = {
  'a menu bar': (
    Fluent2MenuBar(
      menus: [RawMenuEntry(label: 'File', children: _entries)],
    ),
    kPrimaryButton,
  ),
  'a context menu': (
    Fluent2ContextMenu(entries: _entries, child: const Text('File')),
    kSecondaryButton,
  ),
  'a menu of a control': (
    Builder(
      builder: (context) => Fluent2Button(
        onPressed: () => Fluent2Menu.show<String>(
          context,
          items: const [
            Fluent2MenuItem('open', 'Open'),
            Fluent2MenuItem(
              'move',
              'Move to',
              children: [Fluent2MenuItem('inbox', 'Inbox')],
            ),
          ],
        ),
        child: const Text('File'),
      ),
    ),
    kPrimaryButton,
  ),
};

void main() {
  for (final MapEntry(key: name, value: (menu, button)) in _menus.entries) {
    for (final device in Fluent2Device.values) {
      final waits = device == Fluent2Device.windows;
      testWidgets('${waits ? 'waits' : 'opens at once'} in $name, '
          '${device.name}', (tester) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(900, 600);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          Fluent2App(
            device: device,
            home: Align(alignment: Alignment.topLeft, child: menu),
          ),
        );
        final mouse = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
          buttons: button,
        );
        await mouse.addPointer(location: const Offset(899, 599));
        addTearDown(mouse.removePointer);
        await mouse.down(tester.getCenter(find.text('File')));
        await mouse.up();
        await tester.pumpAndSettle();
        await mouse.moveTo(tester.getCenter(find.text('Move to')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 390));
        expect(find.text('Inbox'), waits ? findsNothing : findsOneWidget);
        await tester.pump(const Duration(milliseconds: 20));
        await tester.pumpAndSettle();
        expect(find.text('Inbox'), findsOneWidget);
      });
    }
  }
}
