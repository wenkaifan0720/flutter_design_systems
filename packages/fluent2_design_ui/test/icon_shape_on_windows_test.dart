// On Windows an icon keeps its shape under the pointer, as WinUI's do; on the
// web it is drawn filled.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

void _nothing([Object? _]) {}

const _save = Fluent2Icon(Fluent2Icons.save);
final _regular = find.byIcon(Fluent2Icons.save);
final _filled = find.byIcon(Fluent2Icons.saveFilled);

final _parts = <String, Widget>{
  'button': const Fluent2Button(
    icon: _save,
    onPressed: _nothing,
    child: Text('Save'),
  ),
  'icon button': const Fluent2IconButton(
    _save,
    semanticLabel: 'Save',
    onPressed: _nothing,
  ),
  'toggle button': const Fluent2ToggleButton(
    icon: _save,
    value: false,
    onChanged: _nothing,
    child: Text('Save'),
  ),
  'compound button': const Fluent2CompoundButton(
    icon: _save,
    secondary: Text('To this folder'),
    onPressed: _nothing,
    child: Text('Save'),
  ),
  'menu button': const Fluent2MenuButton(
    icon: _save,
    onPressed: _nothing,
    child: Text('Save'),
  ),
  'split button': const Fluent2SplitButton(
    icon: _save,
    onPressed: _nothing,
    actions: [],
    child: Text('Save'),
  ),
  'toolbar button': const Fluent2Toolbar(
    items: [
      Fluent2ToolbarItem.button(
        icon: _save,
        label: 'Save',
        onPressed: _nothing,
      ),
    ],
  ),
  'toolbar toggle': const Fluent2Toolbar(
    items: [
      Fluent2ToolbarItem.toggle(
        icon: _save,
        label: 'Save',
        checked: false,
        onChanged: _nothing,
      ),
    ],
  ),
  'tab': const Fluent2TabList.items(
    items: [
      Fluent2Tab('Files'),
      Fluent2Tab('Saved', icon: _save),
    ],
    selectedIndex: 0,
    onChanged: _nothing,
  ),
  'menu entry': const Fluent2Menu<int>(
    items: [Fluent2MenuItem(0, 'Save', icon: _save)],
    onSelected: _nothing,
  ),
  'navigation pane': const SizedBox(
    width: 260,
    child: Fluent2NavigationDrawer(
      items: [
        Fluent2NavItem(Fluent2Icon(Fluent2Icons.home), 'Home'),
        Fluent2NavItem(_save, 'Saved'),
      ],
      selectedIndex: 0,
      onDestinationSelected: _nothing,
    ),
  ),
};

void main() {
  Future<void> pump(WidgetTester t, Widget child, Fluent2Device device) async {
    await t.pumpWidget(
      Fluent2App(
        device: device,
        brightness: Brightness.light,
        home: Center(child: child),
      ),
    );
    await t.pumpAndSettle();
  }

  for (final device in [Fluent2Device.windows, Fluent2Device.web]) {
    final keeps = device == Fluent2Device.windows;
    for (final MapEntry(key: name, value: part) in _parts.entries) {
      testWidgets('on ${device.name} the icon of a $name', (t) async {
        await pump(t, part, device);
        expect(_regular, findsOneWidget);
        final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: t.getCenter(_regular));
        await t.pumpAndSettle();
        expect(_filled, keeps ? findsNothing : findsOneWidget);
        await mouse.down(t.getCenter(keeps ? _regular : _filled));
        await t.pump(const Duration(milliseconds: 50));
        expect(_filled, keeps ? findsNothing : findsOneWidget);
        await mouse.up();
        await mouse.removePointer();
        await t.pumpAndSettle();
      });
    }

    testWidgets('on ${device.name} the icon of a person to mention', (t) async {
      final text = RawMentionsController();
      addTearDown(text.dispose);
      await pump(
        t,
        Fluent2Mentions(
          triggers: const [
            RawMentionTrigger(
              '@',
              options: [RawMentionOption('Ada Lovelace', leading: _save)],
            ),
          ],
          child: Fluent2TextField(controller: text),
        ),
        device,
      );
      await t.enterText(find.byType(EditableText), '@');
      await t.pumpAndSettle();
      expect(_regular.evaluate().length + _filled.evaluate().length, 1);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: t.getCenter(find.text('Ada Lovelace')));
      await mouse.moveBy(const Offset(1, 0));
      await t.pumpAndSettle();
      expect(_filled, keeps ? findsNothing : findsOneWidget);
      await mouse.removePointer();
    });

    testWidgets('on ${device.name} the icon of what is chosen is filled', (
      t,
    ) async {
      await pump(
        t,
        const Fluent2ToggleButton(
          icon: _save,
          value: true,
          onChanged: _nothing,
          child: Text('Save'),
        ),
        device,
      );
      expect(_filled, findsOneWidget);
    });
  }
}
