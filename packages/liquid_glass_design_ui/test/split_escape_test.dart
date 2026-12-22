import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawButton;

// A split button's arrow keeps the keyboard when its menu closes with Escape, whether keys or a pointer opened it.
void main() {
  Future<void> pump(WidgetTester t) async {
    t.view
      ..physicalSize = const Size(1200, 800)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => GlassScope(child: child!),
        home: Center(
          child: GlassSplitButton(
            label: const Text('Reply'),
            onPressed: () {},
            menuLabel: 'More',
            items: [
              GlassMenuItem(label: 'Reply all', onSelected: () {}),
              GlassMenuItem(label: 'Forward', onSelected: () {}),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  String? focused(WidgetTester t) {
    final f = FocusManager.instance.primaryFocus?.context;
    if (f == null) return null;
    String? label;
    f.visitAncestorElements((e) {
      if (e.widget is RawButton) {
        label = (e.widget as RawButton).semanticLabel ?? 'Reply';
        return false;
      }
      return true;
    });
    return label;
  }

  testWidgets(
    'opened from the keyboard on the arrow, Escape gives the keyboard back to the arrow',
    (t) async {
      await pump(t);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      expect(focused(t), 'More');
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(find.text('Forward'), findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(find.text('Forward'), findsNothing);
      expect(focused(t), 'More');
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'opened with a click on the arrow, Escape gives the keyboard to the arrow, not the action',
    (t) async {
      await pump(t);
      await t.tap(find.bySemanticsLabel('More'), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(find.text('Forward'), findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(find.text('Forward'), findsNothing);
      expect(focused(t), 'More');
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
