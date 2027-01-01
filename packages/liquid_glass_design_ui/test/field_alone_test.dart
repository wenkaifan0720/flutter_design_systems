import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// A text field with no style of its own looks as the fields beside it: with a Mac's sizes the white box a combo box and a password are, on a
// phone the grey capsule they are there. One an app gives a style keeps it, and in a bar it stays as high as the keys.
void main() {
  SceneBinding.instance;
  const size = Size(900, 640);

  Future<Seen> show(
    WidgetTester t,
    List<Widget> fields, {
    TargetPlatform platform = TargetPlatform.macOS,
    Brightness brightness = Brightness.light,
  }) async {
    await ready(t, size: size);
    await t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        child: stage(
          Overlay.wrap(
            child: Center(
              child: SizedBox(
                width: 240,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 20,
                  children: fields,
                ),
              ),
            ),
          ),
          color: brightness == Brightness.light
              ? const Color(0xFFF2F2F7)
              : const Color(0xFF000000),
          brightness: brightness,
          size: size,
        ),
      ),
    );
    await t.pumpAndSettle();
    return see(t);
  }

  for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'alone it looks as a password does beside it, ${platform.name} ${brightness.name}',
        (t) async {
          final seen = await show(
            t,
            const [
              GlassTextField(key: Key('name'), hintText: 'Name'),
              GlassPasswordField(key: Key('password'), hintText: 'Password'),
            ],
            platform: platform,
            brightness: brightness,
          );
          final name = t.getRect(find.byKey(const Key('name'))),
              password = t.getRect(find.byKey(const Key('password')));
          expect(name.size, password.size);
          // Its middle, its corner and its line are the password's.
          for (final at in [
            Offset(name.width * .75, name.height / 2),
            const Offset(1, 1),
            const Offset(2.5, 2.5),
            Offset(name.width / 2, .5),
          ]) {
            expect(
              seen.at(name.topLeft + at),
              closeTo(seen.at(password.topLeft + at), 1),
              reason: '$at',
            );
          }
        },
      );
    }
  }

  testWidgets('a style of its own stays, and so does its height in a bar', (
    t,
  ) async {
    await show(t, const [
      GlassTextField(key: Key('own'), fieldStyle: GlassTextFieldStyle.filled),
      GlassTextField(key: Key('none')),
      GlassTextField(key: Key('lines'), maxLines: 3),
    ]);
    double high(String key) => t.getSize(find.byKey(Key(key))).height;
    expect(high('own'), 28);
    expect(high('none'), 24);
    await show(t, const [
      GlassToolbar(
        children: [
          SizedBox(width: 160, child: GlassTextField(key: Key('bar'))),
        ],
      ),
    ]);
    expect(high('bar'), 36);
  });
}
