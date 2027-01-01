// The mark of a pull grows with it and keeps its shape. In the little room of a pull that begins it was pressed flat.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/pull_mark.dart';

void main() => testPullMark(
  app: (home) => GlossApp(home: home),
  refresh: (onRefresh, list) =>
      GlossPullToRefresh(onRefresh: onRefresh, child: list),
);
