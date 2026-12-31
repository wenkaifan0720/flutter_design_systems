import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/points.dart';

class _View extends Fake implements ui.FlutterView {
  _View(this.devicePixelRatio);

  @override
  final double devicePixelRatio;
}

class _Page extends Fake implements ui.PlatformDispatcher {
  _Page(this.implicitView, this.views);

  @override
  final ui.FlutterView? implicitView;

  @override
  final List<ui.FlutterView> views;
}

void main() {
  test('points: a page with several apps has the pixels of its screen', () {
    expect(pixelsToAPoint(_Page(_View(2), [_View(2)])), 2);
    expect(pixelsToAPoint(_Page(null, [_View(3), _View(3)])), 3);
    expect(pixelsToAPoint(_Page(null, [])), 1);
  });

  testWidgets('points: by itself it reads those of the app', (t) async {
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);
    expect(pixelsToAPoint(), 2.5);
  });
}
