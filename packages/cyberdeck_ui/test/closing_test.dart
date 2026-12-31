// What a button or a field opens goes as it came: with a movement if it came with
// one, and without standing still first.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  app: (home) => CyberdeckApp(home: home),
  parts: {
    'a menu': () => CyberdeckMenu(
      items: [CyberdeckMenuItem(label: const Text('Copy'), onPressed: () {})],
      anchorBuilder: (context, anchor) =>
          CyberdeckButton(onPressed: anchor.toggle, child: const Text('More')),
    ),
    'a menu bar': () => CyberdeckMenuBar(
      menus: [
        RawMenuEntry(
          label: 'Edit',
          children: [RawMenuEntry(label: 'Copy', onPressed: () {})],
        ),
      ],
    ),
    'a select': () => CyberdeckSelect<String>(
      labelText: 'Paper',
      value: 'A4',
      items: const [
        CyberdeckSelectItem(value: 'A4', label: Text('A4')),
        CyberdeckSelectItem(value: 'A5', label: Text('A5')),
      ],
      onChanged: (_) {},
    ),
    'a popover': () => CyberdeckPopover(
      anchorBuilder: (context, anchor) => CyberdeckButton(
        onPressed: anchor.toggle,
        child: const Text('Sharing'),
      ),
      overlayBuilder: (context, info) => const Text('Only you can read it.'),
    ),
    'a date picker': () => CyberdeckDatePicker(
      labelText: 'Due date',
      value: DateTime(2026, 11, 12),
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      onChanged: (_) {},
    ),
    'a split button': () => CyberdeckSplitButton(
      label: const Text('Save'),
      onPressed: () {},
      actions: [RawSplitAction(label: 'Save a copy', onPressed: () {})],
    ),
  },
);
