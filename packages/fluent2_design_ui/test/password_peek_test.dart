// On Windows a password shows while its button is held, as WinUI's PasswordBox does; on the web a press shows it.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_parts.dart';

void main() {
  const field = 'Password';
  final eye = find.byIcon(Fluent2Icons.eye);

  Future<void> pump(
    WidgetTester t,
    Widget child, {
    Fluent2Device device = Fluent2Device.windows,
  }) => t.pumpWidget(
    Fluent2App(
      device: device,
      brightness: Brightness.light,
      home: Center(child: SizedBox(width: 320, child: child)),
    ),
  );

  bool isShown(WidgetTester t) =>
      !t.widget<EditableText>(find.byType(EditableText)).obscureText;

  for (final (name, build) in <(String, Widget Function(Fluent2InputSize))>[
    (
      'Fluent2PasswordField',
      (size) => Fluent2PasswordField(
        semanticLabel: field,
        size: size,
        onChanged: (_) {},
      ),
    ),
    (
      'Fluent2TextField.password',
      (size) => Fluent2TextField(
        semanticLabel: field,
        size: size,
        password: true,
        onChanged: (_) {},
      ),
    ),
    (
      'Fluent2TextField.obscureText',
      (size) => Fluent2TextField(
        semanticLabel: field,
        size: size,
        obscureText: true,
        onChanged: (_) {},
      ),
    ),
  ]) {
    testWidgets('$name shows the text on Windows while its button is held', (
      t,
    ) async {
      for (final size in Fluent2InputSize.values) {
        await pump(t, KeyedSubtree(key: ValueKey(size), child: build(size)));
        await t.pumpAndSettle();
        final height = t.getSize(find.byType(Fluent2FieldFrame)).height;
        expect(eye, findsNothing, reason: 'nothing to show yet');
        await t.enterText(find.byType(EditableText), 'secret');
        await t.pumpAndSettle();
        expect(eye, findsOneWidget);
        expect(t.getSize(find.byType(Fluent2FieldFrame)).height, height);
        expect(isShown(t), isFalse);

        final hand = await t.startGesture(
          t.getCenter(eye),
          kind: PointerDeviceKind.mouse,
        );
        await t.pump();
        expect(isShown(t), isTrue);
        expect(
          find.byIcon(Fluent2Icons.eyeFilled),
          findsOneWidget,
          reason: 'the icon stays an eye',
        );
        await hand.up();
        await t.pumpAndSettle();
        expect(isShown(t), isFalse);
        await hand.removePointer();

        await t.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
        await t.sendKeyDownEvent(LogicalKeyboardKey.f8);
        await t.pump();
        expect(isShown(t), isTrue);
        await t.sendKeyUpEvent(LogicalKeyboardKey.f8);
        await t.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
        await t.pump();
        expect(isShown(t), isFalse);
      }
    });
  }

  for (final device in [Fluent2Device.web, Fluent2Device.mobile]) {
    testWidgets('a press shows it until the next one, for ${device.name}', (
      t,
    ) async {
      await pump(
        t,
        Fluent2PasswordField(
          semanticLabel: field,
          value: 'secret',
          onChanged: (_) {},
        ),
        device: device,
      );
      await t.pumpAndSettle();
      await t.tap(eye);
      await t.pumpAndSettle();
      expect(isShown(t), isTrue);
      await t.tap(find.byIcon(Fluent2Icons.eyeOff));
      await t.pumpAndSettle();
      expect(isShown(t), isFalse);
    });
  }

  testWidgets('a control of the app\'s own keeps its place on Windows', (
    t,
  ) async {
    await pump(
      t,
      Fluent2TextField(
        semanticLabel: 'PIN',
        obscureText: true,
        trailing: const Icon(Fluent2Icons.lockClosed),
        onChanged: (_) {},
      ),
    );
    await t.enterText(find.byType(EditableText), '1234');
    await t.pumpAndSettle();
    expect(eye, findsNothing);
    expect(find.byIcon(Fluent2Icons.lockClosed), findsOneWidget);
    expect(isShown(t), isFalse);
  });
}
