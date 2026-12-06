// Each part of Neumorphism a mouse drags, as the docs site shows it (the
// examples in drag_cursor/), held to ui_core_test's DesignDragCursorCheck: a
// slider's track takes a click and its thumb grabs, a handle or a wheel grabs,
// a divider shows its resize cursor, and a drag holds grabbing (or that
// cursor) from its first move to its drop, whatever the pointer crosses; an
// off part shows the arrow.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'drag_cursor/slider.dart' as slider;
import 'drag_cursor/slider_off.dart' as slider_off;
import 'drag_cursor/range_slider.dart' as range_slider;
import 'drag_cursor/range_slider_off.dart' as range_slider_off;
import 'drag_cursor/reorderable_list.dart' as reorderable_list;
import 'drag_cursor/resizable_panels.dart' as resizable_panels;
import 'drag_cursor/color_picker.dart' as color_picker;
import 'drag_cursor/wheel_picker.dart' as wheel_picker;
import 'drag_cursor/wheel_picker_off.dart' as wheel_picker_off;

void main() {
  final parts = <String, Widget Function()>{
    'slider': () => const slider.SetVolume(),
    'slider, off': () => const slider_off.SetVolume(),
    'range slider': () => const range_slider.ChoosePriceRange(),
    'range slider, off': () => const range_slider_off.ChoosePriceRange(),
    'reorderable list': () => const reorderable_list.OrderStops(),
    'resizable panels': () => const resizable_panels.ResizePanes(),
    'color picker': () => const color_picker.ChooseInk(),
    'wheel picker': () => const wheel_picker.ChooseDay(),
    'wheel picker, off': () => const wheel_picker_off.ChooseDay(),
  };
  for (final MapEntry(key: name, value: part) in parts.entries) {
    testWidgets('$name: each part a mouse drags says so, and holds it for '
        'the whole drag', (tester) async {
      tester.view.physicalSize = const Size(1440, 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        NeumorphicApp(
          home: Center(key: const Key('part'), child: part()),
        ),
      );
      await tester.pumpAndSettle();
      final report = await const DesignDragCursorCheck(label: 'Neumorphism')
          .check(
            tester.element(find.byKey(const Key('part'))),
            sendEventToBinding: tester.sendEventToBinding,
            pump: tester.pump,
          );
      report.verify();
    });
  }
}
