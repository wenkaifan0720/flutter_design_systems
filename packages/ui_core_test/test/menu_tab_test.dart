// testTabLeavesMenu on a menu drawn here.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/menu_tab.dart';

void main() {
  testTabLeavesMenu(
    app: (home) => WidgetsApp(
      color: const Color(0xFFFFFFFF),
      textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: home,
    ),
    menus: {
      'a menu': () => RawPopover(
        arrowKeyNavigation: true,
        anchorBuilder: (context, anchor) => RawButton(
          onPressed: anchor.toggle,
          builder: (context, _, _) => const Text('Sort'),
        ),
        overlayBuilder: (context, info) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in ['Name', 'Date'])
              RawButton(
                onPressed: () {},
                builder: (context, _, _) =>
                    SizedBox(width: 120, height: 36, child: Text(item)),
              ),
          ],
        ),
      ),
    },
  );
}
