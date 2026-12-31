// A toast is as wide as its words and its action need.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => RetroDesktopApp(home: home),
    show: (context, message, action) => showRetroDesktopSnackBar(
      context,
      message,
      actionLabel: action,
      onAction: () {},
    ),
    showWithoutAction: showRetroDesktopSnackBar,
  );

  testWidgets('it is as wide as its words on a tablet too', (tester) async {
    tester.view
      ..physicalSize = const Size(834, 1194)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late BuildContext page;
    await tester.pumpWidget(
      RetroDesktopApp(
        home: Builder(
          builder: (context) {
            page = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    showRetroDesktopSnackBar(
      page,
      'Saved',
      actionLabel: 'Undo',
      onAction: () {},
    );
    await tester.pumpAndSettle();
    final notice = tester.getRect(find.byType(RetroDesktopSnackBar));
    // Its room is 520.
    expect(notice.width, lessThan(500));
    expect(notice.center.dx, closeTo(417, 1));
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
