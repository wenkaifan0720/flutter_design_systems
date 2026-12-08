// A text field in a form: reset() clears the errors and takes the text back
// to what the field first showed, the controller's text when the field was
// first built (or its initialValue), undoing text typed or set in code
// since; clearing the controller after it empties the field. As the
// README's "clear the form after a save" snippet does it.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/plain_page.dart';

void main() {
  Future<(GlobalKey<RawFormState>, VoidCallback)> pumpForm(
    WidgetTester tester, {
    TextEditingController? controller,
    String? initialValue,
  }) async {
    final form = GlobalKey<RawFormState>();
    late StateSetter rebuild;
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: retroDesktopPages,
        debugShowCheckedModeBanner: false,
        builder: (context, page) =>
            RetroDesktopHost(brightness: Brightness.light, child: page!),
        home: StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return RetroDesktopScaffold(
              appBar: const RetroDesktopAppBar(title: Text('Add a book')),
              body: RawForm(
                key: form,
                child: RetroDesktopTextField(
                  labelText: 'Title',
                  controller: controller,
                  initialValue: initialValue,
                  validator: (v) =>
                      (v ?? '').length > 12 ? 'Twelve letters at most' : null,
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    return (form, () => rebuild(() {}));
  }

  String shown(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText)).controller.text;

  testWidgets("reset() clears the error and takes the controller's first "
      'text back; clear() then empties the field', (tester) async {
    final title = TextEditingController(text: 'Piranesi');
    addTearDown(title.dispose);
    final (form, rebuild) = await pumpForm(tester, controller: title);

    await tester.enterText(find.byType(EditableText), 'The Left Hand');
    await tester.pump();
    // A rebuild after the typing doesn't move what reset() goes back to.
    rebuild();
    await tester.pump();
    expect(form.currentState!.submit(), isFalse);
    await tester.pump();
    expect(find.text('Twelve letters at most'), findsOneWidget);

    form.currentState!.reset();
    await tester.pump();
    expect(find.text('Twelve letters at most'), findsNothing);
    expect(title.text, 'Piranesi');
    expect(shown(tester), 'Piranesi');

    title.clear();
    await tester.pump();
    expect(shown(tester), isEmpty);
    expect(find.text('Piranesi'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('text set in code is undone too', (tester) async {
    final title = TextEditingController();
    addTearDown(title.dispose);
    final (form, _) = await pumpForm(tester, controller: title);
    title.text = 'Stoner';
    await tester.pump();
    expect(shown(tester), 'Stoner');

    form.currentState!.reset();
    await tester.pump();
    expect(title.text, isEmpty);
    expect(shown(tester), isEmpty);
  });

  testWidgets('with no controller, reset() takes initialValue back', (
    tester,
  ) async {
    final (form, _) = await pumpForm(tester, initialValue: 'Piranesi');
    await tester.enterText(find.byType(EditableText), 'The Left Hand');
    await tester.pump();
    expect(form.currentState!.submit(), isFalse);
    await tester.pump();

    form.currentState!.reset();
    await tester.pump();
    expect(find.text('Twelve letters at most'), findsNothing);
    expect(shown(tester), 'Piranesi');
    expect(tester.takeException(), isNull);
  });
}
