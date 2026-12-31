// Several rows of a list chosen with Shift and Ctrl.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  testWidgets('Shift with an arrow and Ctrl with a click add rows', (t) async {
    var chosen = {'Inbox'};
    await t.pumpWidget(
      RetroDesktopApp(
        home: StatefulBuilder(
          builder: (context, setState) => RawListSelection<String>(
            values: const ['Inbox', 'Drafts', 'Sent', 'Trash'],
            selected: chosen,
            multiple: true,
            onChanged: (now) => setState(() => chosen = now),
            child: ListView(
              children: [
                for (final item in ['Inbox', 'Drafts', 'Sent', 'Trash'])
                  RawListSelectionItem<String>(
                    value: item,
                    builder: (context, row) => RetroDesktopListTile(
                      title: Text(item),
                      selected: row.selected,
                      onPressed: row.press,
                      focusNode: row.focusNode,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Inbox'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await t.pumpAndSettle();
    expect(chosen, {'Inbox', 'Drafts'});
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.tap(find.text('Trash'), kind: PointerDeviceKind.mouse);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await t.pumpAndSettle();
    expect(chosen, {'Inbox', 'Drafts', 'Trash'});
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
}
