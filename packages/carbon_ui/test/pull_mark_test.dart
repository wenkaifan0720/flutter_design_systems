// The mark of a pull grows with it and keeps its shape. In the little room of a pull that begins it was pressed flat.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/pull_mark.dart';

void main() => testPullMark(
  app: (home) => CarbonApp(home: home),
  refresh: (onRefresh, list) =>
      CarbonPullToRefresh(onRefresh: onRefresh, child: list),
);
