import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A sheet and a popover stay as they are under a route that comes over them, an alert most of all.
void main() {
  late bool open;
  late List<bool> asked;
  late BuildContext page, inside;
  late void Function(VoidCallback) set;
  final list = ScrollController(), words = TextEditingController();
  final field = find.byKey(const Key('field')), opener = FocusNode();
  tearDownAll(() {
    list.dispose();
    words.dispose();
    opener.dispose();
  });
  setUp(() {
    open = false;
    asked = [];
    words.clear();
  });

  Widget content(BuildContext context) {
    inside = context;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassTextField(key: const Key('field'), controller: words),
        SizedBox(
          height: 200,
          child: ListView.builder(
            controller: list,
            itemCount: 40,
            itemBuilder: (context, i) =>
                SizedBox(height: 40, child: Text('$i')),
          ),
        ),
      ],
    );
  }

  Widget part(BuildContext context, {required bool sheet}) => StatefulBuilder(
    builder: (context, setState) {
      page = context;
      set = setState;
      void changed(bool to) {
        asked.add(to);
        setState(() => open = to);
      }

      final button = GlassButton(
        focusNode: opener,
        onPressed: () => setState(() => open = true),
        child: const Text('Open'),
      );
      return sheet
          ? GlassSheet(
              open: open,
              onOpenChanged: changed,
              heights: const [.5, .9],
              content: content,
              child: Center(child: button),
            )
          : Center(
              child: GlassPopover(
                open: open,
                onOpenChanged: changed,
                content: (context) =>
                    SizedBox(width: 260, child: content(context)),
                child: button,
              ),
            );
    },
  );

  // The page in the app's own navigator or, [nested], in one of its own, as a tab has.
  Future<void> show(
    WidgetTester t, {
    required bool sheet,
    bool nested = false,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = sheet ? const Size(440, 900) : const Size(1000, 800);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        home: Builder(
          builder: (context) => !nested
              ? part(context, sheet: sheet)
              : Navigator(
                  onGenerateRoute: (_) => GlassPageRoute(
                    builder: (context) => part(context, sheet: sheet),
                  ),
                ),
        ),
      ),
    );
    opener.requestFocus();
    await t.pump();
    set(() => open = true);
    await t.pumpAndSettle();
    await t.showKeyboard(field);
    t.testTextInput.enterText('Lisbon');
    list.jumpTo(120);
    await t.pumpAndSettle();
  }

  Future<List<String>> ask(WidgetTester t, BuildContext from) async {
    final said = <String>[];
    showGlassAlert(
      from,
      title: 'Discard it?',
      actions: [
        GlassAlertAction(
          label: 'Keep',
          cancel: true,
          onPressed: () => said.add('Keep'),
        ),
        GlassAlertAction(
          label: 'Discard',
          onPressed: () {
            said.add('Discard');
            set(() => open = false);
          },
        ),
      ],
    ).ignore();
    await t.pumpAndSettle();
    expect(find.text('Discard it?'), findsOneWidget);
    return said;
  }

  bool typing() =>
      find
          .descendant(of: field, matching: find.byType(EditableText))
          .evaluate()
          .isNotEmpty &&
      (find
                  .descendant(of: field, matching: find.byType(EditableText))
                  .evaluate()
                  .single
                  .widget
              as EditableText)
          .focusNode
          .hasPrimaryFocus;

  for (final sheet in [true, false]) {
    final what = sheet ? 'a sheet' : 'a popover';
    for (final (where, nested, from) in [
      ('from the page', false, () => page),
      ('from its content', false, () => inside),
      ('over the app, from the page of a tab', true, () => page),
      ('over the app, from its content in a tab', true, () => inside),
    ]) {
      BuildContext pushes() =>
          nested ? Navigator.of(from(), rootNavigator: true).context : from();

      testWidgets('$what stays as it is under an alert $where', (t) async {
        await show(t, sheet: sheet, nested: nested);
        expect(typing(), isTrue);
        final at = t.getRect(field);
        final said = await ask(t, pushes());
        expect('$open $asked', 'true []');
        expect(t.getRect(field), at);
        expect(typing(), isFalse);
        await t.tap(find.text('Keep'));
        await t.pumpAndSettle();
        expect(said, ['Keep']);
        expect('$open $asked', 'true []');
        expect(t.getRect(field), at);
        expect((words.text, list.offset), ('Lisbon', 120));
        expect(typing(), isTrue);
        // And it is as it was for what comes next: a tap beside it closes it.
        await t.tapAt(const Offset(20, 60));
        await t.pumpAndSettle();
        expect('$open $asked', 'false [false]');
        expect(field, findsNothing);
        expect(opener.hasPrimaryFocus, isTrue);
      });

      testWidgets('$what takes nothing under an alert $where', (t) async {
        await show(t, sheet: sheet, nested: nested);
        final at = t.getRect(field);
        final said = await ask(t, pushes());
        for (final to in [const Offset(20, 60), at.center]) {
          await t.tapAt(to);
          await t.dragFrom(to, const Offset(0, 200));
          await t.pumpAndSettle();
        }
        await t.sendKeyEvent(LogicalKeyboardKey.keyA);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        expect('$open $asked $said', 'true [] []');
        expect(t.getRect(field), at);
        expect((words.text, list.offset), ('Lisbon', 120));
        expect(typing(), isFalse);
        // Escape and the system's back are the alert's, one at a time.
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(find.text('Discard it?'), findsNothing);
        expect('$open $asked $said', 'true [] [Keep]');
        await ask(t, pushes());
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        expect(find.text('Discard it?'), findsNothing);
        expect('$open $asked', 'true []');
        // A navigator of a tab's own hears of no back by itself.
        if (nested) return;
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        expect('$open $asked', 'false [false]');
      });

      testWidgets('$what closes with the answer to an alert $where', (t) async {
        await show(t, sheet: sheet, nested: nested);
        await ask(t, pushes());
        await t.tap(find.text('Discard'));
        await t.pumpAndSettle();
        expect(field, findsNothing);
        expect(asked, isEmpty);
        expect(opener.hasPrimaryFocus, isTrue);
        expect(t.binding.hasScheduledFrame, isFalse);
      });

      testWidgets('the app closes $what under an alert $where', (t) async {
        await show(t, sheet: sheet, nested: nested);
        await ask(t, pushes());
        set(() => open = false);
        await t.pump();
        await t.pump(const Duration(milliseconds: 50));
        // It goes as ever, not at once.
        expect(field, findsOneWidget);
        await t.pumpAndSettle();
        expect(field, findsNothing);
        expect(find.text('Discard it?'), findsOneWidget);
        expect(opener.hasPrimaryFocus, isFalse);
        await t.tap(find.text('Keep'));
        await t.pumpAndSettle();
        expect(asked, isEmpty);
        expect(opener.hasPrimaryFocus, isTrue);
        // It opens again.
        set(() => open = true);
        await t.pumpAndSettle();
        expect(field, findsOneWidget);
      });
    }

    testWidgets('$what stays under a page, two alerts deep too', (t) async {
      await show(t, sheet: sheet);
      final at = t.getRect(field);
      Navigator.of(page)
          .push(GlassPageRoute<void>(builder: (_) => const Text('Next')))
          .ignore();
      await t.pumpAndSettle();
      expect(find.text('Next'), findsOneWidget);
      final next = t.element(find.text('Next'));
      await ask(t, next);
      await t.tap(find.text('Keep'));
      await t.pumpAndSettle();
      expect('$open $asked', 'true []');
      Navigator.of(page).pop();
      await t.pumpAndSettle();
      expect('$open $asked', 'true []');
      expect(t.getRect(field), at);
      expect((words.text, list.offset), ('Lisbon', 120));
      expect(typing(), isTrue);
    });
  }
}
