import 'dart:async' show unawaited;

import 'package:flutter/gestures.dart'
    show PointerDeviceKind, PointerScrollEvent;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// An iPad with a pointer and a keyboard, and an iPhone with the same: a button, a popover, a menu, a search, a sheet that leaves the page in use and
// an alert.
void main() {
  SceneBinding.instance;
  Future<Map<String, Object?>> tried(WidgetTester t, Size size) async {
    await ready(t, size: size);
    final told = <String>[], scroll = ScrollController();
    addTearDown(scroll.dispose);
    var about = false, sheet = false, grid = false, count = 4.0;
    final words = TextEditingController();
    addTearDown(words.dispose);
    late StateSetter change;
    late BuildContext page;
    await t.pumpWidget(
      GlassApp(
        home: StatefulBuilder(
          builder: (context, set) {
            change = set;
            return GlassSheet(
              open: sheet,
              onOpenChanged: (on) => set(() => sheet = on),
              heights: const [.3, .9],
              undimmedUpTo: .3,
              content: (context) => const GlassTextField(
                key: ValueKey('place'),
                semanticLabel: 'Place',
              ),
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.all(20),
                children: [
                  for (final name in ['Save', 'Send'])
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: GlassButton(
                        onPressed: () => told.add(name),
                        child: Text(name),
                      ),
                    ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: GlassPopover(
                      open: about,
                      onOpenChanged: (on) => set(() => about = on),
                      content: (context) => const SizedBox(
                        width: 160,
                        height: 80,
                        child: Text('Three walks'),
                      ),
                      child: GlassButton(
                        onPressed: () => set(() => about = !about),
                        child: const Text('About'),
                      ),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: GlassMenu(
                      semanticLabel: 'View',
                      items: [
                        GlassMenuItem(
                          label: 'Grid',
                          checked: grid,
                          closeOnActivate: false,
                          onPressed: () => set(() => grid = !grid),
                        ),
                        GlassMenuItem(
                          label: 'Rename',
                          onPressed: () => told.add('Rename'),
                        ),
                      ],
                      child: const Text('View'),
                    ),
                  ),
                  GlassSearchField(controller: words),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: GlassStepper(
                      value: count,
                      semanticLabel: 'Count',
                      onChanged: (to) => set(() => count = to),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: GlassCalendar(
                      value: DateTime(2027, 3, 10),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                      onChanged: (day) => told.add('${day.day}'),
                    ),
                  ),
                  Builder(
                    builder: (context) {
                      page = context;
                      return const SizedBox(height: 1500);
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
    await t.pumpAndSettle();
    final got = <String, Object?>{};
    List<String> said() {
      final all = [...told];
      told.clear();
      return all;
    }

    Future<void> key(LogicalKeyboardKey key, [LogicalKeyboardKey? held]) async {
      if (held != null) await t.sendKeyDownEvent(held);
      await t.sendKeyEvent(key);
      if (held != null) await t.sendKeyUpEvent(held);
      await t.pumpAndSettle();
    }

    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset(size.width - 4, 300));
    Future<void> to(Offset at) async {
      await mouse.moveTo(at);
      await t.pump(const Duration(milliseconds: 60));
    }

    Future<void> click(Offset at) async {
      await to(at);
      await mouse.down(at);
      await t.pump(const Duration(milliseconds: 60));
      await mouse.up();
      await t.pumpAndSettle();
    }

    Offset at(String words) => t.getCenter(find.text(words).first);
    bool there(String words) => find.text(words).evaluate().isNotEmpty;

    final save = at('Save');
    await to(save);
    await mouse.down(save);
    await t.pump(const Duration(milliseconds: 60));
    await to(save + const Offset(0, 300));
    await mouse.up();
    await t.pumpAndSettle();
    got['pressed, slid off and let go'] = said();
    await to(save);
    await mouse.down(save);
    await to(save + const Offset(0, 300));
    await to(save);
    await mouse.up();
    await t.pumpAndSettle();
    got['and slid back'] = said();

    await click(at('About'));
    got['a click opens the popover'] = there('Three walks');
    await click(at('About'));
    got['one on its button'] = there('Three walks');
    await click(at('About'));
    await click(at('Save'));
    got['one on another button closes it alone'] =
        '${there('Three walks')}, ${said()}';

    await click(at('View'));
    final rest = await see(t);
    await to(at('Rename'));
    await t.pumpAndSettle();
    got['a pointer on a row of a menu changes'] = (await see(t)).changed(rest);
    await click(at('Grid'));
    got['a click on the row that stays'] = '$grid, ${there('Rename')}';
    await key(LogicalKeyboardKey.escape);
    got['Escape'] = there('Rename');

    await click(t.getCenter(find.byType(EditableText)));
    await t.enterText(find.byType(EditableText), 'oak');
    await t.pumpAndSettle();
    await click(Offset(size.width - 8, size.height - 8));
    got['a click away from the search'] =
        '${words.text}, ${t.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus}';

    final stepper = t.getRect(find.byType(GlassStepper));
    await click(stepper.centerRight - const Offset(12, 0));
    got['a click on the plus'] = count;
    await click(at('12'));
    got['one on a day'] = said();
    await click(at('March 2027'));
    got['one on the month brings the wheels for the days'] =
        there('April') && find.text('12').hitTestable().evaluate().isEmpty;

    // A sheet under which the page stays in use.
    change(() => sheet = true);
    await t.pumpAndSettle();
    await click(at('Send'));
    got['a click on the page under the sheet'] = '$sheet, ${said()}';
    await t.sendEventToBinding(
      PointerScrollEvent(
        position: Offset(size.width - 8, 200),
        scrollDelta: const Offset(0, 90),
      ),
    );
    await t.pumpAndSettle();
    got['a wheel there'] = scroll.offset;
    scroll.jumpTo(0);
    await t.pumpAndSettle();
    await click(t.getCenter(find.byKey(const ValueKey('place'))));
    await key(LogicalKeyboardKey.period, LogicalKeyboardKey.metaLeft);
    got['Command-Period closes it'] = !sheet;
    change(() => sheet = false);
    await t.pumpAndSettle();

    Future<void> ask() async {
      unawaited(
        showGlassAlert(
          page,
          title: 'Save?',
          actions: [
            GlassAlertAction(
              label: 'Cancel',
              cancel: true,
              onPressed: () => told.add('Cancel'),
            ),
            GlassAlertAction(
              label: 'Keep',
              isDefaultAction: true,
              onPressed: () => told.add('Keep'),
            ),
          ],
        ),
      );
      await t.pumpAndSettle();
    }

    await ask();
    await key(LogicalKeyboardKey.enter);
    got['Return in an alert'] = said();
    await ask();
    await key(LogicalKeyboardKey.period, LogicalKeyboardKey.metaLeft);
    got['Command-Period in an alert'] = said();
    if (there('Save?')) await key(LogicalKeyboardKey.escape);
    got['and Escape'] = said();
    return got;
  }

  for (final (name, size) in const [
    ('an iPad', Size(1024, 768)),
    ('an iPhone', Size(402, 874)),
  ]) {
    testWidgets(
      'on $name',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (t) async => expect(await tried(t, size), {
        'pressed, slid off and let go': <String>[],
        'and slid back': ['Save'],
        'a click opens the popover': true,
        'one on its button': false,
        'one on another button closes it alone': 'false, []',
        // An iPad's has a grey capsule there.
        'a pointer on a row of a menu changes': Rect.zero,
        'a click on the row that stays': 'true, true',
        'Escape': false,
        'a click away from the search': 'oak, false',
        'a click on the plus': 5.0,
        'one on a day': ['12'],
        'one on the month brings the wheels for the days': true,
        'a click on the page under the sheet': 'true, [Send]',
        'a wheel there': 90.0,
        'Command-Period closes it': true,
        'Return in an alert': ['Keep'],
        'Command-Period in an alert': ['Cancel'],
        'and Escape': <String>[],
      }),
    );
  }
}
