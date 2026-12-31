import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Return on a sheet with a default button, as on a Mac: it presses that button from a field of one line too, and Space the one the keyboard is
// on.
void main() {
  late List<String> done;
  setUp(() => done = []);
  double? count;
  final fields = {
    for (final name in ['title', 'notes', 'search', 'count', 'city', 'tag'])
      name: FocusNode(debugLabel: name),
  };
  tearDownAll(() {
    for (final node in fields.values) {
      node.dispose();
    }
  });

  Widget sheet({
    bool marked = true,
    bool ready = true,
    bool typed = true,
    bool inside = false,
    TextEditingController? title,
  }) {
    count = 1;
    return TapRegionSurface(
      child: stage(
        size: const Size(900, 900),
        GlassSizes.desktop(
          child: Overlay.wrap(
            child: GlassSheet(
              open: true,
              onOpenChanged: (_) => done.add('closed'),
              content: (context) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (typed) ...[
                    GlassTextField(
                      focusNode: fields['title'],
                      controller: title,
                    ),
                    GlassTextField(focusNode: fields['notes'], maxLines: 3),
                    GlassTextField(
                      focusNode: fields['search'],
                      onSubmitted: (_) => done.add('searched'),
                    ),
                    StatefulBuilder(
                      builder: (context, set) => GlassNumberField(
                        focusNode: fields['count'],
                        value: count,
                        onChanged: (now) => set(() => count = now),
                      ),
                    ),
                    GlassTextField(
                      focusNode: fields['tag'],
                      textInputAction: TextInputAction.next,
                    ),
                  ],
                  if (inside)
                    GlassPopover(
                      open: true,
                      onOpenChanged: (_) {},
                      content: (_) => GlassButton(
                        autofocus: true,
                        onPressed: () => done.add('inside'),
                        child: const Text('Inside'),
                      ),
                      child: const Text('More'),
                    ),
                  GlassButton(
                    onPressed: () => done.add('cancel'),
                    child: const Text('Cancel'),
                  ),
                  GlassButton(
                    isDefaultAction: marked,
                    onPressed: ready ? () => done.add('create $count') : null,
                    child: const Text('Create'),
                  ),
                ],
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> key(WidgetTester t, LogicalKeyboardKey key) async {
    await t.sendKeyEvent(key);
    await t.pumpAndSettle();
  }

  Future<void> on(WidgetTester t, String part) async {
    if (fields[part] case final node?) {
      node.requestFocus();
    } else {
      Focus.of(t.element(find.text(part))).requestFocus();
    }
    await t.pumpAndSettle();
  }

  const enter = LogicalKeyboardKey.enter;

  for (final (what, over) in <(String, Widget Function(Widget))>[
    (
      'sheet',
      (words) => GlassSheet(
        open: true,
        semanticLabel: 'Details',
        content: (_) => words,
        child: const SizedBox.expand(),
      ),
    ),
    (
      'popover',
      (words) => Center(
        child: GlassPopover(
          open: true,
          onOpenChanged: (_) {},
          content: (_) => words,
          child: const SizedBox(width: 40, height: 40),
        ),
      ),
    ),
  ]) {
    testWidgets('a screen reader finds each line of a $what by itself', (
      t,
    ) async {
      final reader = t.ensureSemantics();
      await t.pumpWidget(
        stage(
          Overlay.wrap(
            child: over(
              const Column(
                mainAxisSize: MainAxisSize.min,
                children: [Text('Owner: Mara'), Text('Edited: 14 June')],
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      for (final line in ['Owner: Mara', 'Edited: 14 June']) {
        expect(find.semantics.byLabel(line), findsOne);
      }
      reader.dispose();
    });
  }

  testWidgets('with nothing in it that takes the keyboard Return presses it', (
    t,
  ) async {
    await t.pumpWidget(sheet(typed: false));
    await t.pumpAndSettle();
    await key(t, enter);
    expect(done, ['create 1.0']);
  });

  testWidgets('from a field of one line, once however long it is held', (
    t,
  ) async {
    await t.pumpWidget(sheet());
    await t.pumpAndSettle();
    await on(t, 'title');
    await t.sendKeyDownEvent(enter);
    await t.sendKeyRepeatEvent(enter);
    await t.sendKeyRepeatEvent(enter);
    await t.sendKeyUpEvent(enter);
    await t.pumpAndSettle();
    expect(done, ['create 1.0']);
    await key(t, LogicalKeyboardKey.numpadEnter);
    expect(done, ['create 1.0', 'create 1.0']);
  });

  testWidgets('a number just typed is told first', (t) async {
    await t.pumpWidget(sheet());
    await t.pumpAndSettle();
    await on(t, 'count');
    await t.enterText(
      find.descendant(
        of: find.byType(GlassNumberField),
        matching: find.byType(EditableText),
      ),
      '12',
    );
    await key(t, enter);
    expect(done, ['create 12.0']);
  });

  testWidgets('not from a field that has a use for Return', (t) async {
    await t.pumpWidget(sheet());
    await t.pumpAndSettle();
    for (final field in ['notes', 'search', 'tag']) {
      await on(t, field);
      expect(fields[field]!.hasFocus, isTrue);
      await key(t, enter);
      expect(done, isEmpty, reason: field);
    }
  });

  // A title that grows by lines but ends at Return, as Reminders' and Stint's.
  testWidgets('from a field of several lines that Return ends', (t) async {
    final title = FocusNode();
    addTearDown(title.dispose);
    await t.pumpWidget(
      stage(
        GlassSizes.desktop(
          child: Overlay.wrap(
            child: GlassSheet(
              open: true,
              onOpenChanged: (_) {},
              content: (context) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GlassTextField(
                    focusNode: title,
                    maxLines: null,
                    textInputAction: TextInputAction.done,
                  ),
                  GlassButton(
                    isDefaultAction: true,
                    onPressed: () => done.add('create'),
                    child: const Text('Create'),
                  ),
                ],
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    title.requestFocus();
    await t.pumpAndSettle();
    await key(t, enter);
    expect(done, ['create']);
  });

  testWidgets('not with Command, Control or Option', (t) async {
    await t.pumpWidget(sheet());
    await t.pumpAndSettle();
    await on(t, 'title');
    for (final held in [
      LogicalKeyboardKey.metaLeft,
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.altLeft,
    ]) {
      await t.sendKeyDownEvent(held);
      await key(t, enter);
      await t.sendKeyUpEvent(held);
      expect(done, isEmpty, reason: held.debugName);
    }
  });

  testWidgets('not while a word is composed', (t) async {
    final title = TextEditingController();
    addTearDown(title.dispose);
    await t.pumpWidget(sheet(title: title));
    await t.pumpAndSettle();
    await on(t, 'title');
    title.value = const TextEditingValue(
      text: 'ni',
      selection: TextSelection.collapsed(offset: 2),
      composing: TextRange(start: 0, end: 2),
    );
    await t.pump();
    await key(t, enter);
    expect(done, isEmpty);
    title.value = const TextEditingValue(
      text: 'ni',
      selection: TextSelection.collapsed(offset: 2),
    );
    await t.pump();
    await key(t, enter);
    expect(done, ['create 1.0']);
  });

  testWidgets('on another button too, which Space presses', (t) async {
    await t.pumpWidget(sheet());
    await t.pumpAndSettle();
    await on(t, 'Cancel');
    await key(t, enter);
    expect(done, ['create 1.0']);
    await key(t, LogicalKeyboardKey.space);
    expect(done, ['create 1.0', 'cancel']);
  });

  testWidgets('off, or without one, Return presses the button it is on', (
    t,
  ) async {
    for (final marked in [true, false]) {
      done.clear();
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(sheet(marked: marked, ready: !marked));
      await t.pumpAndSettle();
      await on(t, 'title');
      await key(t, enter);
      expect(done, isEmpty);
      await on(t, 'Cancel');
      await key(t, enter);
      expect(done, ['cancel'], reason: marked ? 'off' : 'none');
    }
  });

  testWidgets(
    'an alert presses its answer also from a field that has a use for Return, once that is told',
    (t) async {
      await t.pumpWidget(
        GlassApp(
          home: Builder(
            builder: (context) => GlassButton(
              onPressed: () => showGlassAlert(
                context,
                title: 'Name the album',
                content: GlassTextField(
                  autofocus: true,
                  onSubmitted: (name) => done.add('named $name'),
                ),
                actions: [
                  GlassAlertAction(
                    label: 'Cancel',
                    cancel: true,
                    onPressed: () => done.add('cancel'),
                  ),
                  GlassAlertAction(
                    label: 'Save',
                    isDefaultAction: true,
                    onPressed: () => done.add('save'),
                  ),
                ],
              ),
              child: const Text('New album'),
            ),
          ),
        ),
      );
      await t.tap(find.text('New album'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(EditableText), 'Coast');
      await t.sendKeyDownEvent(enter);
      // A browser's field hears it too.
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.sendKeyUpEvent(enter);
      await t.pumpAndSettle();
      expect(done, ['named Coast', 'save']);
    },
  );

  testWidgets('a button that lies on a pane of glass is its default one, too', (
    t,
  ) async {
    await t.pumpWidget(
      GlassApp(
        home: GlassSizes.desktop(
          child: GlassSheet(
            open: true,
            onOpenChanged: (_) {},
            content: (_) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GlassTextField(focusNode: fields['title']),
                Glass(
                  child: GlassButton.onGlass(
                    isDefaultAction: true,
                    onPressed: () => done.add('done'),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await on(t, 'title');
    await key(t, enter);
    expect(done, ['done']);
  });

  testWidgets('Return in a popover over the sheet stays there', (t) async {
    await t.pumpWidget(sheet(typed: false, inside: true));
    await t.pumpAndSettle();
    await on(t, 'Inside');
    await key(t, enter);
    expect(done, ['inside']);
  });
}
