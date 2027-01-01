// The mark of a pull grows with it and keeps its shape. In the little room of a pull that begins it was pressed flat.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/pull_mark.dart';

void main() => testPullMark(
  app: (home) => MinimalApp(home: home),
  refresh: (onRefresh, list) =>
      MinimalRefreshIndicator(onRefresh: onRefresh, child: list),
);
