// A selection menu stays inside the overlay. A bar stands above the selection where it fits, else below it; where
// neither side has room (a short view, a large text size, a tall menu), it stands on the side with more room, moved in
// as far as it must to stay on the screen. It ran past the bottom of a short view before, as a menu of rows grown with
// the text size went below a field too near the bottom to take it.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _menu = ValueKey('menu');

Widget _app({
  required Offset above,
  required Offset below,
  required double height,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  supportedLocales: RawWidgetsLocalizations.supportedLocales,
  localizationsDelegates: const [
    RawWidgetsLocalizations.delegate,
    DefaultWidgetsLocalizations.delegate,
  ],
  pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
      PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
  home: RawTextSelectionMenu(
    anchors: TextSelectionToolbarAnchors(
      primaryAnchor: above,
      secondaryAnchor: below,
    ),
    buttonItems: [
      ContextMenuButtonItem(
        type: ContextMenuButtonType.copy,
        label: 'Copy',
        onPressed: () {},
      ),
    ],
    layout: RawTextSelectionMenuLayout.bar,
    builder: (context, menu) =>
        SizedBox(key: _menu, width: 200, height: height),
  ),
);

void main() {
  // A bar is the menu on a phone.
  const phones = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
  });

  Future<Rect> menuIn(
    WidgetTester tester,
    Size view, {
    required double above,
    required double below,
    required double height,
  }) async {
    tester.view.physicalSize = view;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        above: Offset(view.width / 2, above),
        below: Offset(view.width / 2, below),
        height: height,
      ),
    );
    return tester.getRect(find.byKey(_menu));
  }

  testWidgets('a bar with room above the selection stands above it', (
    tester,
  ) async {
    final menu = await menuIn(
      tester,
      const Size(390, 844),
      above: 400,
      below: 440,
      height: 120,
    );
    expect(menu.bottom, 400 - 8);
  }, variant: phones);

  testWidgets('a bar with no room above stands below the selection', (
    tester,
  ) async {
    final menu = await menuIn(
      tester,
      const Size(390, 844),
      above: 100,
      below: 140,
      height: 120,
    );
    expect(menu.top, greaterThanOrEqualTo(140));
    expect(menu.bottom, lessThanOrEqualTo(844 - 8));
  }, variant: phones);

  testWidgets('a bar with room on neither side stays inside the view, on '
      'the side with more room', (tester) async {
    // Near the top: more room below.
    var menu = await menuIn(
      tester,
      const Size(390, 255),
      above: 100,
      below: 140,
      height: 120,
    );
    expect(menu.top, greaterThanOrEqualTo(8));
    expect(menu.bottom, 255 - 8);
    // Near the bottom: more room above.
    menu = await menuIn(
      tester,
      const Size(390, 255),
      above: 200,
      below: 240,
      height: 200,
    );
    expect(menu.top, 8);
    expect(menu.bottom, lessThanOrEqualTo(255 - 8));
  }, variant: phones);
}
