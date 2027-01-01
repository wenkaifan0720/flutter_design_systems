import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/search.dart';

// The page of trees with its search at the foot on a phone, and at the top on an iPad, in a wide window and on a Mac.
void main() {
  for (final (name, size, safe, keyboard, way, text) in [
    ('phone', const Size(402, 874), 34.0, 336.0, TextDirection.ltr, 1.0),
    ('phone, rtl', const Size(402, 874), 34.0, 336.0, TextDirection.rtl, 1.0),
    ('phone, large', const Size(402, 874), 34.0, 336.0, TextDirection.ltr, 3.0),
    ('iPad', const Size(834, 1194), 20.0, 400.0, TextDirection.ltr, 1.0),
    ('wide', const Size(1440, 900), 0.0, 0.0, TextDirection.ltr, 1.0),
  ]) {
    testWidgets(
      '$name: a search finds, goes on without the keyboard, and ends with the whole list back',
      (t) async {
        t.view
          ..devicePixelRatio = 1
          ..physicalSize = size;
        addTearDown(t.view.reset);
        Widget page(double high) => MediaQuery(
          data: MediaQueryData(
            size: size,
            viewPadding: EdgeInsets.only(bottom: safe),
            padding: EdgeInsets.only(bottom: high > 0 ? 0 : safe),
            viewInsets: EdgeInsets.only(bottom: high),
            textScaler: TextScaler.linear(text),
          ),
          child: Shortcuts(
            shortcuts: WidgetsApp.defaultShortcuts,
            child: Actions(
              actions: WidgetsApp.defaultActions,
              child: Directionality(
                textDirection: way,
                child: const FocusScope(autofocus: true, child: SearchPage()),
              ),
            ),
          ),
        );
        final words = find.byType(EditableText), top = size.width >= 600;
        await t.pumpWidget(page(0));
        await t.pumpAndSettle();
        expect(find.byType(GlassToolbar), top ? findsNothing : findsOneWidget);
        expect(find.text('Alder'), findsOneWidget);
        await t.tap(words);
        await t.pumpWidget(page(keyboard));
        await t.pumpAndSettle();
        // At the foot, the bar's title gives its room to the page.
        expect(
          find.text('Trees').hitTestable(),
          top ? findsOneWidget : findsNothing,
        );
        if (top) {
          expect(
            t.getRect(find.byType(GlassToolbarSearch)),
            Rect.fromLTRB(size.width - 290, 10, size.width - 10, 54),
          );
        }
        await t.enterText(words, 'el');
        await t.pumpAndSettle();
        expect(find.text('Elm'), findsOneWidget);
        expect(find.text('Alder'), findsNothing);
        await t.testTextInput.receiveAction(TextInputAction.search);
        await t.pumpWidget(page(0));
        await t.pumpAndSettle();
        expect(find.text('Alder'), findsNothing);
        await t.tap(
          top ? find.bySemanticsLabel('Clear text') : find.byType(GlassButton),
        );
        await t.pumpAndSettle();
        expect(find.text('Alder'), findsOneWidget);
        expect(find.text('Trees').hitTestable(), findsOneWidget);
        expect(t.takeException(), isNull);
      },
    );
  }

  for (final size in const [Size(402, 874), Size(834, 1194)]) {
    testWidgets(
      '${size.width}, under the title: a suggestion becomes a token, and places narrow what is found',
      (t) async {
        t.view
          ..devicePixelRatio = 1
          ..physicalSize = size;
        addTearDown(t.view.reset);
        await t.pumpWidget(
          MediaQuery(
            data: MediaQueryData(size: size),
            child: const Directionality(
              textDirection: TextDirection.ltr,
              child: FocusScope(autofocus: true, child: SearchPage()),
            ),
          ),
        );
        await t.pumpAndSettle();
        for (final next in ['Search button', 'Search under the title']) {
          await t.tap(find.bySemanticsLabel('Where to search'));
          await t.pumpAndSettle();
          await t.tap(find.text(next));
          await t.pumpAndSettle();
        }
        await t.drag(find.byType(ListView), const Offset(0, 120));
        await t.pumpAndSettle();
        await t.tap(find.byType(EditableText));
        await t.pumpAndSettle();
        expect(find.text('Suggested'), findsOneWidget);
        await t.tap(find.text('Evergreen'));
        await t.pumpAndSettle();
        expect(find.text('Suggested'), findsNothing);
        expect(find.text('Evergreen'), findsOneWidget);
        expect(find.text('Holly'), findsOneWidget);
        expect(find.text('Alder'), findsNothing);
        await t.tap(find.text('Needles').first);
        await t.pumpAndSettle();
        expect(find.text('Holly'), findsNothing);
        expect(find.text('Cedar'), findsOneWidget);
        await t.tap(
          find.bySemanticsLabel(size.width < 600 ? 'Close' : 'Clear text'),
        );
        await t.pumpAndSettle();
        expect(find.text(size.width < 600 ? 'Alder' : 'Cedar'), findsOneWidget);

        if (size.width < 600) expect(find.text('Evergreen'), findsNothing);
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets('Mac: the search is at the end of the bar at the top', (t) async {
    const size = Size(1440, 900);
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: size),
        child: Shortcuts(
          shortcuts: WidgetsApp.defaultShortcuts,
          child: const Actions(
            actions: {},
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: GlassDeviceScope(
                device: GlassDevice.desktop,
                child: FocusScope(autofocus: true, child: SearchPage()),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final words = find.byType(EditableText),
        field = t.getRect(find.byType(GlassToolbarSearch));
    expect(find.byType(GlassToolbar), findsNothing);
    expect(field.right, 1430);
    expect(field.width, 240);
    expect(field.top, lessThan(20));
    await t.tap(words);
    await t.enterText(words, 'el');
    await t.pumpAndSettle();
    expect(find.text('Elm'), findsOneWidget);
    expect(find.text('Alder'), findsNothing);
    expect(find.text('Trees').hitTestable(), findsOneWidget);
    expect(t.getRect(find.byType(GlassToolbarSearch)), field);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.text('Alder'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('on an iPad the search can fill the middle of the bar', (
    t,
  ) async {
    const size = Size(834, 1194);
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: size),
        child: Shortcuts(
          shortcuts: WidgetsApp.defaultShortcuts,
          child: Actions(
            actions: WidgetsApp.defaultActions,
            child: const Directionality(
              textDirection: TextDirection.ltr,
              child: FocusScope(autofocus: true, child: SearchPage()),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    for (final next in [
      'Search button',
      'Search under the title',
      'Search in the middle',
    ]) {
      await t.tap(find.bySemanticsLabel('Where to search'));
      await t.pumpAndSettle();
      await t.tap(find.text(next));
      await t.pumpAndSettle();
    }
    final field = t.getRect(find.byType(GlassToolbarSearch)),
        title = t.getRect(find.text('Trees').hitTestable());
    expect(field.left - title.right, closeTo(12, .5));
    expect(field.width, greaterThan(300));
    await t.tap(find.byType(EditableText));
    await t.enterText(find.byType(EditableText), 'el');
    await t.pumpAndSettle();
    expect(t.getRect(find.byType(GlassToolbarSearch)), field);
    expect(find.text('Elm'), findsOneWidget);
    expect(find.text('Alder'), findsNothing);
    expect(t.takeException(), isNull);
  });
}
