// Each change ui_core 2.0.0 makes that dart fix can make, used once; dart fix makes it (ui_core_200.dart.expect).
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

RawShapeLimits? x0;

Widget field(RawInputDecoratorBuilder layout) =>
    RawInputDecorator(builder: layout, invalid: true, child: const SizedBox());

bool wrong(RawInputDecorator decorator, RawInputDecoratorDetails parts) =>
    decorator.invalid || parts.invalid;

RawSwipeAction delete() =>
    RawSwipeAction(label: 'Delete', onPressed: () {}, destructive: true);

bool removes(RawSwipeAction action) => action.destructive;

Widget range(RawSegmentBuilder<String> face) => RawSegmentedButton<String>(
  options: const ['day', 'week'],
  selected: const {'day'},
  onSelectionChanged: null,
  itemBuilder: face,
  selectFollowsFocus: true,
);

Widget toaster(RawToastBuilder toast) => RawToaster(
  toastBuilder: toast,
  tick: const Duration(milliseconds: 50),
  child: const SizedBox(),
);

RawMotionPolicy policy(bool reduce) => RawMotionPolicy(reduceMotion: reduce);

Widget slides() => RawCarousel(
  itemCount: 3,
  itemBuilder: (context, i) => Text('$i'),
  duration: const Duration(milliseconds: 200),
);

Widget shell(RawAdaptiveShell model) => RawAdaptiveShell.branches(
  destinations: model.destinations,
  selectedIndex: 0,
  onDestinationSelected: (_) {},
  destinationBuilder: model.destinationBuilder,
  navigationBuilder: model.navigationBuilder,
  branches: [(context) => const SizedBox()],
  transitionDuration: const Duration(milliseconds: 100),
);
