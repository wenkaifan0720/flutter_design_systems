@Tags(['alone'])
library;

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'reader_tree.dart';

// Whatever opens and closes, a screen reader on a Mac goes on hearing the app: the binding fails a test by itself where the engine would take no more.
void main() {
  ReaderTreeBinding.ensureInitialized();
  const name = 'Note';
  Widget words(BuildContext _) => const Padding(
    padding: EdgeInsets.all(24),
    child: Text('Three crates, left at the door'),
  );
  final rows = [
    GlassMenuItem(label: 'First', onPressed: () {}),
    GlassMenuItem.submenu(
      label: 'More',
      items: [GlassMenuItem(label: 'Third', onPressed: () {})],
    ),
  ];
  Widget calls(FutureOr<void> Function(BuildContext context) open) => Builder(
    builder: (context) => GlassButton(
      onPressed: () => unawaited(Future.sync(() => open(context))),
      child: const Text(name),
    ),
  );
  Widget day(GlassDatePickerMode mode) => GlassDatePicker(
    semanticLabel: name,
    mode: mode,
    value: DateTime(2027, 1, 12, 9, 41),
    firstDate: DateTime(2026),
    lastDate: DateTime(2028),
    onChanged: (_) {},
  );

  final parts = <String, Widget Function(bool open, ValueChanged<bool> set)>{
    'a button that unfolds': (open, set) => GlassUnfold(
      open: open,
      onOpenChanged: set,
      semanticLabel: name,
      content: words,
      child: const Text(name),
    ),
    'a menu': (_, _) =>
        GlassMenu(semanticLabel: name, items: rows, child: const Text(name)),
    'a submenu': (_, _) =>
        GlassMenu(semanticLabel: name, items: rows, child: const Text(name)),
    'a context menu': (_, _) => GlassContextMenu(
      items: rows,
      child: const SizedBox(width: 120, height: 60, child: Text(name)),
    ),
    'a menu from the app': (_, _) => calls(
      (context) => showGlassMenu(context, semanticLabel: 'Menu', items: rows),
    ),
    'a menu picker': (_, _) => GlassMenuPicker<int>(
      semanticLabel: name,
      value: 1,
      options: const [1, 2],
      labelOf: (at) => 'Size $at',
      onChanged: (_) {},
    ),
    'a split button': (_, _) => GlassSplitButton(
      label: const Text('Send'),
      menuLabel: name,
      onPressed: () {},
      items: rows,
    ),
    'a date': (_, _) => day(GlassDatePickerMode.date),
    'a time': (_, _) => day(GlassDatePickerMode.time),
    'a colour': (_, _) => GlassColorWell(
      semanticLabel: name,
      value: const Color(0xFF3366CC),
      onChanged: (_) {},
    ),
    'completions': (_, _) => SizedBox(
      width: 240,
      child: GlassComboBox<String>(
        semanticLabel: name,
        options: const ['Lisbon', 'Porto'],
        onSelected: (_) {},
      ),
    ),
    'a popover': (open, set) => GlassPopover(
      open: open,
      onOpenChanged: set,
      semanticLabel: 'Delivery',
      content: words,
      child: GlassButton(onPressed: () => set(true), child: const Text(name)),
    ),
    'a menu in a popover': (_, _) => GlassPopover(
      open: true,
      onOpenChanged: (_) {},
      content: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: GlassMenu(
          semanticLabel: name,
          items: rows,
          child: const Text(name),
        ),
      ),
      child: const Text('Page'),
    ),
    'a card at a link': (_, _) => GlassHoverCard(
      openDelay: Duration.zero,
      content: words,
      child: const Text(name),
    ),
    'a sheet': (open, set) => GlassSheet(
      open: open,
      onOpenChanged: set,
      semanticLabel: 'Delivery',
      content: words,
      child: Center(
        child: GlassButton(onPressed: () => set(true), child: const Text(name)),
      ),
    ),
    'a sheet beside which the page is used': (open, set) => GlassSheet(
      open: open,
      onOpenChanged: set,
      semanticLabel: 'Delivery',
      heights: const [.3, .9],
      height: open ? .9 : .3,
      undimmedUpTo: .3,
      content: words,
      child: Center(
        child: GlassButton(onPressed: () => set(true), child: const Text(name)),
      ),
    ),
    'a full sheet': (_, _) => calls(
      (context) => showGlassSheet<void>(
        context,
        semanticLabel: 'Delivery',
        heights: const [1],
        builder: words,
      ),
    ),
    'a choice': (open, set) => GlassConfirmationDialog(
      open: open,
      onOpenChanged: set,
      title: 'Delete?',
      actions: [GlassAlertAction(label: 'Archive', onPressed: () {})],
      child: GlassButton(onPressed: () => set(true), child: const Text(name)),
    ),
    'an alert': (_, _) => calls(
      (context) => showGlassAlert(
        context,
        title: 'Delete?',
        actions: [
          GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
        ],
      ),
    ),
    'a palette': (_, _) => calls(
      (context) => showGlassCommandPalette(
        context,
        commands: [GlassCommand(label: 'Go', onPressed: () {})],
      ),
    ),
    'a side panel': (open, set) => GlassInspector(
      open: open,
      onOpenChanged: set,
      semanticLabel: 'Delivery',
      inspector: Builder(builder: words),
      child: Center(
        child: GlassButton(
          onPressed: () => set(!open),
          child: const Text(name),
        ),
      ),
    ),
    'a page': (_, _) => calls(
      (context) => Navigator.push(
        context,
        GlassPageRoute<void>(
          builder: (context) => Center(child: words(context)),
        ),
      ),
    ),
  };

  for (final device in GlassDevice.values) {
    for (final MapEntry(key: what, value: part) in parts.entries) {
      // With a Mac's sizes they are typed into and open nothing.
      if (device == GlassDevice.desktop &&
          {'a date', 'a time'}.contains(what)) {
        continue;
      }
      testWidgets('$what, with the sizes of a ${device.name}', (t) async {
        final handle = t.ensureSemantics();
        final pages = GlobalKey<NavigatorState>();
        var open = false;
        await t.pumpWidget(
          GlassApp(
            device: device,
            navigatorKey: pages,
            home: StatefulBuilder(
              builder: (context, set) =>
                  Center(child: part(open, (to) => set(() => open = to))),
            ),
          ),
        );
        Future<void> goes([int frames = 24]) async {
          for (var i = 0; i < frames; i++) {
            await t.pump(const Duration(milliseconds: 40));
          }
        }

        String heard() => find.semantics
            .byPredicate((node) => node.label.isNotEmpty)
            .evaluate()
            .map((node) => node.label)
            .join('|');
        TestGesture? mouse;
        Future<void> opens({bool reader = true}) async {
          // As glass folds back its words are there twice.
          final at = find.text(name).first;
          switch (what) {
            case 'a context menu':
              await t.tap(
                at,
                buttons: kSecondaryButton,
                kind: PointerDeviceKind.mouse,
              );
            case 'a card at a link':
              mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
              await mouse!.addPointer(location: t.getCenter(at));
            case _ when !reader && what != 'completions':
              // What goes still hides the page from a reader.
              await t.tap(
                at,
                kind: PointerDeviceKind.mouse,
                warnIfMissed: false,
              );
            case 'completions':
              await t.enterText(find.byType(EditableText), 'L');
            default:
              t.semantics.tap(
                find.semantics
                    .byPredicate(
                      (node) =>
                          node.label.startsWith(name) &&
                          node.getSemanticsData().hasAction(
                            SemanticsAction.tap,
                          ),
                    )
                    .first,
              );
          }
          if (what == 'a submenu') {
            await goes();
            await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
            await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
            await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          }
        }

        Future<void> closes() async {
          if (what == 'a page') {
            pages.currentState!.maybePop().ignore();
          } else if (what == 'a side panel') {
            t.semantics.tap(
              find.semantics
                  .byPredicate((node) => node.label.startsWith(name))
                  .first,
            );
          } else if (what == 'a card at a link') {
            await mouse?.removePointer();
            mouse = null;
          } else {
            await t.sendKeyEvent(LogicalKeyboardKey.escape);
          }
        }

        await goes();
        final rest = heard();
        await opens();
        await goes();
        expect(heard(), isNot(rest), reason: 'it opened');
        await closes();
        await goes();
        // Closed while it still comes, and opened while it still goes.
        for (final frames in [1, 4]) {
          if (find.text(name).evaluate().isEmpty) break;
          await opens(reader: false);
          await goes(frames);
          await closes();
          await goes(frames);
          if (what != 'a page' && find.text(name).evaluate().isNotEmpty) {
            await opens(reader: false);
            await goes(frames);
            await closes();
          }
          await goes();
        }
        handle.dispose();
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }
  }
}
