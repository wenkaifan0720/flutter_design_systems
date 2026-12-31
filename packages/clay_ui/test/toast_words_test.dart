// A toast is as wide as its words and its action need, and both are of one size.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  Object show(BuildContext context, String message, String? action) =>
      showClayToast(context, message, actionLabel: action, onAction: () {});

  testToast(
    app: (home) => ClayApp(home: home),
    show: show,
    showWithoutAction: showClayToast,
  );

  testWidgets('the action is as large as the words beside it', (tester) async {
    late BuildContext page;
    await tester.pumpWidget(
      ClayApp(
        home: Builder(
          builder: (context) {
            page = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    show(page, 'Entry deleted', 'Undo');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    double sizeOf(String words) => tester
        .renderObject<RenderParagraph>(
          find.text(words, findRichText: true).last,
        )
        .text
        .style!
        .fontSize!;
    expect(sizeOf('Undo'), sizeOf('Entry deleted'));
    await tester.pumpAndSettle(const Duration(seconds: 15));
  });
}
