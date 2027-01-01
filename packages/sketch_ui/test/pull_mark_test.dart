// The mark of a pull grows with it and keeps its shape. In the little room of a pull that begins it was pressed flat.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/pull_mark.dart';

void main() => testPullMark(
  app: (home) => SketchApp(home: home),
  refresh: (onRefresh, list) =>
      SketchPullToRefresh(onRefresh: onRefresh, child: list),
);
