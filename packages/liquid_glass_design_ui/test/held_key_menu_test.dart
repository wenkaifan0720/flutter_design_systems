// Return and Space held down on what has keys of its own: a menu with a Mac's sizes, a menu's rows and a sidebar's places.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

const _enter = LogicalKeyboardKey.enter;

Future<void> _hold(WidgetTester t, LogicalKeyboardKey key) async {
  await t.sendKeyDownEvent(key);
  for (var i = 0; i < 30; i++) {
    await t.pump(const Duration(milliseconds: 33));
    await t.sendKeyRepeatEvent(key);
  }
  await t.sendKeyUpEvent(key);
  await t.pumpAndSettle();
}

void main() {
  for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
    testWidgets(
      'a key held on the button of a menu opens it and chooses nothing',
      (t) async {
        final chosen = <String>[];
        await t.pumpWidget(
          GlassApp(
            home: Center(
              child: GlassMenu(
                semanticLabel: 'Sort files',
                items: [
                  for (final sort in ['Name', 'Date'])
                    GlassMenuItem(
                      label: sort,
                      onPressed: () => chosen.add(sort),
                    ),
                ],
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Sort'),
                ),
              ),
            ),
          ),
        );
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        await _hold(t, _enter);
        expect(find.text('Date'), findsOneWidget);
        expect(chosen, isEmpty);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await t.pump();
        await _hold(t, _enter);
        expect(chosen, hasLength(1));
      },
      variant: TargetPlatformVariant({platform}),
    );
  }

  testWidgets('a place of a sidebar is chosen once', (t) async {
    final chosen = <String>[];
    await t.pumpWidget(
      GlassApp(
        home: SizedBox(
          width: 280,
          child: GlassSidebar<String>(
            sections: [
              GlassSidebarSection(
                items: [
                  for (final box in ['Letters', 'Drafts'])
                    GlassSidebarItem(
                      value: box,
                      icon: const SizedBox.square(dimension: 16),
                      label: Text(box),
                    ),
                ],
              ),
            ],
            value: '',
            onChanged: chosen.add,
          ),
        ),
      ),
    );
    for (var i = 0; i < 3 && chosen.isEmpty; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      await _hold(t, _enter);
    }
    expect(chosen, hasLength(1));
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
}
