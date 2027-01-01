// The mark of a pull grows with it and keeps its shape. In the little room of a pull that begins it was pressed flat.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/pull_mark.dart';

void main() => testPullMark(
  app: (home) => FrostedApp(home: home),
  refresh: (onRefresh, list) =>
      FrostedRefreshIndicator(onRefresh: onRefresh, child: list),
);
