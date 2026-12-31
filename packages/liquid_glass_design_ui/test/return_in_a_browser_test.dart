import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/return_presses.dart';

// The return key of the keyboard on a phone's or a tablet's screen, which a browser tells the page of as a real one: in a field it is the
// field's, on a button and in an alert it does what a real Return does. Also with `flutter test --platform chrome`.
void main() {
  setUp(() => ReturnPresses.web = true);
  tearDown(() => ReturnPresses.web = kIsWeb);
  const enter = LogicalKeyboardKey.enter;
  const touch = {TargetPlatform.iOS, TargetPlatform.android};

  for (final over in ['sheet', 'popover']) {
    testWidgets('in a field of a $over', (t) async {
      final title = FocusNode(), cancel = FocusNode();
      addTearDown(title.dispose);
      addTearDown(cancel.dispose);
      var created = 0;
      Widget content(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 200, child: GlassTextField(focusNode: title)),
          GlassButton(
            focusNode: cancel,
            onPressed: () {},
            child: const Text('Cancel'),
          ),
          GlassButton(
            isDefaultAction: true,
            onPressed: () => created++,
            child: const Text('Create'),
          ),
        ],
      );
      await t.pumpWidget(
        GlassApp(
          home: Center(
            child: over == 'sheet'
                ? GlassSheet(
                    open: true,
                    onOpenChanged: (_) {},
                    content: content,
                    child: const Text('Page'),
                  )
                : GlassPopover(
                    open: true,
                    onOpenChanged: (_) {},
                    content: content,
                    child: const Text('Page'),
                  ),
          ),
        ),
      );
      await t.pump(const Duration(seconds: 2));
      Future<int> onReturn(FocusNode at) async {
        at.requestFocus();
        await t.pump();
        expect(at.hasFocus, isTrue);
        await t.sendKeyEvent(enter);
        await t.pump(const Duration(seconds: 1));
        return created;
      }

      final typed = touch.contains(defaultTargetPlatform) ? 0 : 1;
      expect(await onReturn(title), typed, reason: 'in the field');
      expect(await onReturn(cancel), typed + 1, reason: 'on a button');
      // An app hears no such key of the keyboard on its screen, so there it is a real one.
      ReturnPresses.web = false;
      expect(await onReturn(title), typed + 2, reason: 'in an app');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    }, variant: TargetPlatformVariant.all());
  }

  testWidgets('in the field of an alert it answers', (t) async {
    late BuildContext page;
    var saved = 0;
    await t.pumpWidget(
      GlassApp(
        home: Builder(
          builder: (context) {
            page = context;
            return const SizedBox();
          },
        ),
      ),
    );
    showGlassAlert(
      page,
      title: 'Name the album',
      content: const GlassTextField(autofocus: true),
      actions: [
        GlassAlertAction(
          label: 'Save',
          isDefaultAction: true,
          onPressed: () => saved++,
        ),
      ],
    ).ignore();
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(
      FocusManager.instance.primaryFocus!.context!
          .findAncestorWidgetOfExactType<GlassTextField>(),
      isNotNull,
    );
    await t.sendKeyEvent(enter);
    await t.pump(const Duration(seconds: 1));
    expect(saved, 1);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  }, variant: TargetPlatformVariant.all());
}
