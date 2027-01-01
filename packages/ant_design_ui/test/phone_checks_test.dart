import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/action_sheet.dart';
import 'package:ui_core_test/page_keyboard.dart';
import 'package:ui_core_test/swipe_back.dart';

void main() {
  final phone = AntThemeData.light(device: AntDevice.mobile);
  Widget app(Widget home) => AntApp(theme: phone, home: home);

  testPageKeyboard(
    app: app,
    page: (body) => AntLayout(
      navBar: const AntNavBar(title: Text('Harbour film')),
      child: body,
    ),
    overTabBar: (body) => AntLayout(
      navBar: const AntNavBar(title: Text('Harbour film')),
      tabBar: AntTabBar(
        selectedIndex: 0,
        onChanged: (_) {},
        items: const [
          AntTabBarItem(icon: AntIcon(AntIcons.homeOutlined), label: 'Today'),
          AntTabBarItem(icon: AntIcon(AntIcons.checkOutlined), label: 'Tasks'),
        ],
      ),
      child: body,
    ),
    field: const AntInput(labelText: 'Comment'),
  );

  testSheetKeyboard(
    app: app,
    open: (context, builder) => showAntPopup<void>(
      context: context,
      semanticLabel: 'New task',
      builder: (context) => SingleChildScrollView(child: builder(context)),
    ),
    field: const AntInput(labelText: 'Comment'),
  );

  testSwipeBack(
    app: ({navigatorKey, builder, home}) => AntApp(
      theme: phone,
      navigatorKey: navigatorKey,
      builder: builder,
      home: home,
    ),
    route: (builder) => AntPageRoute<void>(builder: builder),
  );

  testActionSheet(
    app: app,
    open: (context, rows) => showAntActionSheet(
      context: context,
      extra: const Text('Move to'),
      cancelLabel: const Text('Cancel'),
      actions: [for (final row in rows) AntAction(row, onPressed: () {})],
    ),
  );
}
