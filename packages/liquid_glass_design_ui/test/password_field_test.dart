import 'package:flutter/rendering.dart' show SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/ring.dart' show Ring;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// A password with an eye at the field's end that shows it and hides it again.
void main() {
  SceneBinding.instance;
  const phone = Size(402, 800), pad = Size(1024, 768);

  // Fields need an overlay for their selection; a new one each time, as initialEntries count only once.
  Widget overlaid(Widget child) => Overlay(
    key: UniqueKey(),
    initialEntries: [OverlayEntry(builder: (context) => Center(child: child))],
  );

  Future<void> show(
    WidgetTester t, {
    bool desk = false,
    bool on = true,
    bool hideOnBlur = true,
    TextDirection way = TextDirection.ltr,
    double text = 1,
  }) async {
    await ready(t, size: desk ? pad : phone);
    // A Mac's sizes on a Mac, reached by a pointer.
    Widget sized(Widget child) => desk
        ? RawPlatformScope(
            platform: TargetPlatform.macOS,
            child: GlassSizes.desktop(child: child),
          )
        : GlassSizes.touch(child: child);
    await t.pumpWidget(
      stage(
        overlaid(
          sized(
            SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  GlassPasswordField(
                    hintText: 'Password',
                    semanticLabel: 'Password',
                    enabled: on,
                    hideOnBlur: hideOnBlur,
                  ),
                  const GlassTextField(semanticLabel: 'Name'),
                ],
              ),
            ),
          ),
        ),
        way: way,
        text: text,
        size: desk ? pad : phone,
      ),
    );
  }

  EditableText words(WidgetTester t) =>
      t.widget<EditableText>(find.byType(EditableText).first);
  Finder eye(String label) => find.bySemanticsLabel(label);

  testWidgets(
    'the eye shows the password and hides it again, and the keys stay in the field',
    (t) async {
      final seeing = t.ensureSemantics();
      await show(t);
      await t.enterText(find.byType(EditableText).first, 'tide-42');
      await t.pump();
      expect(words(t).obscureText, isTrue);
      await t.tap(eye('Show password'));
      await t.pumpAndSettle();
      expect(words(t).obscureText, isFalse);
      expect(words(t).focusNode.hasFocus, isTrue);
      expect(words(t).controller.text, 'tide-42');
      await t.tap(eye('Hide password'));
      await t.pumpAndSettle();
      expect(words(t).obscureText, isTrue);
      expect(words(t).focusNode.hasFocus, isTrue);
      seeing.dispose();
    },
  );

  testWidgets(
    'a screen reader hears the eye as a button, selected while the password shows',
    (t) async {
      final seeing = t.ensureSemantics();
      await show(t);
      expect(
        t.getSemantics(eye('Show password')),
        isSemantics(isButton: true, isSelected: false, hasTapAction: true),
      );
      await t.tap(eye('Show password'));
      await t.pumpAndSettle();
      expect(
        t.getSemantics(eye('Hide password')),
        isSemantics(isButton: true, isSelected: true),
      );
      seeing.dispose();
    },
  );

  testWidgets('a password that shows hides when the keys leave the field', (
    t,
  ) async {
    final seeing = t.ensureSemantics();
    for (final hide in [true, false]) {
      await show(t, hideOnBlur: hide);
      await t.tap(find.byType(EditableText).first);
      await t.pump();
      await t.tap(eye('Show password'));
      await t.pumpAndSettle();
      await t.tap(find.byType(EditableText).last);
      await t.pumpAndSettle();
      expect(words(t).obscureText, hide);
    }
    seeing.dispose();
  });

  testWidgets('Tab reaches the eye after the field, and Space flips it', (
    t,
  ) async {
    await show(t, desk: true);
    await t.tap(find.byType(EditableText).first);
    await t.pump();
    final rings = find.byWidgetPredicate((w) => w is Ring && w.shown);
    expect(
      rings,
      findsOneWidget,
      reason: 'round the field while its words have the keys',
    );
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(words(t).focusNode.hasFocus, isFalse);
    // One ring at a time: round the eye, not round the field too.
    expect(rings, findsOneWidget);
    expect(
      t.getSize(rings).height,
      lessThan(t.getSize(find.byType(GlassTextField).first).height),
    );
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pumpAndSettle();
    expect(words(t).obscureText, isFalse);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(words(t).obscureText, isTrue);
  });

  testWidgets(
    "the eye lies in the field's line: a phone's capsule stays 48 high, a Mac's box 24; at the end, the start right to left",
    (t) async {
      final seeing = t.ensureSemantics();
      await show(t);
      expect(t.getSize(find.byType(GlassTextField).first).height, 48);
      final field = t.getRect(find.byType(GlassTextField).first),
          mark = t.getRect(eye('Show password'));
      expect(mark.right, lessThanOrEqualTo(field.right - 16 + .01));
      expect(mark.center.dy, closeTo(field.center.dy, .5));
      await show(t, desk: true);
      expect(t.getSize(find.byType(GlassTextField).first).height, 24);
      expect(
        t.widget<GlassTextField>(find.byType(GlassTextField).first).fieldStyle,
        GlassTextFieldStyle.bordered,
      );
      await show(t, way: TextDirection.rtl);
      final rtl = t.getRect(find.byType(GlassTextField).first);
      expect(t.getRect(eye('Show password')).left, lessThan(rtl.center.dx));
      seeing.dispose();
    },
  );

  testWidgets('with twice the text the eye grows with the words', (t) async {
    final seeing = t.ensureSemantics();
    await show(t);
    final small = t.getSize(eye('Show password')).width;
    await show(t, text: 2);
    expect(t.getSize(eye('Show password')).width, greaterThan(small * 1.6));
    seeing.dispose();
  });

  testWidgets("off, the eye can't be pressed and the password stays hidden", (
    t,
  ) async {
    final seeing = t.ensureSemantics();
    await show(t, on: false);
    expect(
      t.getSemantics(eye('Show password')),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
    );
    await t.tap(eye('Show password'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(words(t).obscureText, isTrue);
    seeing.dispose();
  });

  testWidgets(
    'told after Return, a wrong password leaves the cursor in the emptied field for the next try, unless something else took the focus',
    (t) async {
      await ready(t, size: phone);
      final node = FocusNode(), other = FocusNode();
      addTearDown(node.dispose);
      addTearDown(other.dispose);
      String? error;
      late StateSetter told;
      await t.pumpWidget(
        stage(
          overlaid(
            GlassSizes.touch(
              child: SizedBox(
                width: 300,
                child: StatefulBuilder(
                  builder: (context, set) {
                    told = set;
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GlassPasswordField(
                          focusNode: node,
                          hintText: 'Password',
                          errorText: error,
                          onChanged: (_) => set(() => error = null),
                          onSubmitted: (password) => set(
                            () => error = password == 'glass'
                                ? null
                                : 'Wrong password',
                          ),
                        ),
                        GlassTextField(focusNode: other, hintText: 'Name'),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          size: phone,
        ),
      );
      final field = find.byType(EditableText).first;
      await t.tap(field);
      await t.enterText(field, 'sea');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(find.text('Wrong password'), findsOneWidget);
      expect(node.hasFocus, isTrue);
      await t.enterText(field, 'g');
      await t.pump();
      expect(find.text('Wrong password'), findsNothing);
      // An answer that comes after the person has moved on leaves the focus where it is.
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pump();
      other.requestFocus();
      await t.pump();
      told(() => error = 'Wrong password');
      await t.pumpAndSettle();
      expect(other.hasFocus, isTrue);
      expect(node.hasFocus, isFalse);
    },
  );

  testWidgets(
    'a wrong password empties the field and says so under it, where its words start, until a character is typed; a screen reader hears the field as invalid',
    (t) async {
      final seeing = t.ensureSemantics();
      await ready(t, size: phone);
      final words = TextEditingController();
      addTearDown(words.dispose);
      String? error;
      late StateSetter told;
      await t.pumpWidget(
        stage(
          overlaid(
            GlassSizes.touch(
              child: SizedBox(
                width: 300,
                child: StatefulBuilder(
                  builder: (context, set) {
                    told = set;
                    return GlassPasswordField(
                      controller: words,
                      hintText: 'Password',
                      semanticLabel: 'Password',
                      errorText: error,
                    );
                  },
                ),
              ),
            ),
          ),
          size: phone,
        ),
      );
      await t.enterText(find.byType(EditableText), 'Coast-Path');
      await t.pump();
      expect(find.text('Wrong password'), findsNothing);
      told(() => error = 'Wrong password');
      await t.pump();
      expect(words.text, isEmpty);
      final box = t.getRect(find.byType(GlassTextField)),
          message = t.getRect(find.text('Wrong password'));
      expect(message.top - box.bottom, closeTo(8, .5));
      expect(message.left - box.left, closeTo(16, .05));
      expect(
        t.getSemantics(find.byType(EditableText)).validationResult,
        SemanticsValidationResult.invalid,
      );
      await t.enterText(find.byType(EditableText), 'C');
      await t.pump();
      expect(find.text('Wrong password'), findsNothing);
      expect(
        t.getSemantics(find.byType(EditableText)).validationResult,
        isNot(SemanticsValidationResult.invalid),
      );
      // The app takes it back as the password changes; the next wrong one is told again.
      told(() => error = null);
      await t.pump();
      told(() => error = 'Wrong password');
      await t.pump();
      expect(words.text, isEmpty);
      expect(find.text('Wrong password'), findsOneWidget);
      seeing.dispose();
    },
  );
}
