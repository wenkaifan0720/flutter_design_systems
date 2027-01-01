// The mark of a pull grows with it and keeps its shape. In the little room of a pull that begins it was pressed flat.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/pull_mark.dart';

void main() => testPullMark(
  app: (home) => Fluent2App(home: home),
  refresh: (onRefresh, list) =>
      Fluent2RefreshIndicator(onRefresh: onRefresh, child: list),
);
