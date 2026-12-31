// testRowMoves and testSwipeActions on rows drawn here.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/row_actions.dart';

void main() {
  Widget app(Widget home) => WidgetsApp(
    color: const Color(0xFFFFFFFF),
    textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: home,
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => RawReorderableList<String>(
      items: items,
      labelOf: (item) => item,
      onReorder: onReorder,
      itemBuilder: (context, item, reorder) => Row(
        children: [
          Expanded(
            child: RawButton(
              onPressed: () {},
              builder: (context, _, _) => Text('Open $item'),
            ),
          ),
          reorder.handle(const SizedBox(width: 40, height: 40)),
        ],
      ),
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => RawSwipeActions(
      endActions: [RawSwipeAction(label: action, onPressed: onAction)],
      actionBuilder: (context, action, _) => Text(action.label),
      child: Stack(
        children: [
          RawButton(onPressed: () {}, builder: (context, _, _) => Text(title)),
          const Positioned.fill(child: IgnorePointer(child: SizedBox())),
        ],
      ),
    ),
  );
}
