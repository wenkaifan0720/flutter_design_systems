// RawMotion in place of the dampingRatio and stiffness pairs (ui_core 3.1.0).
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

Widget _box(BuildContext context) => const SizedBox();

void motions(TickerProvider vsync) {
  RawToaster(
    toastBuilder: (context, details) => _box(context),
    dampingRatio: 0.8,
    stiffness: 900,
    child: const SizedBox(),
  );
  RawToaster(
    toastBuilder: (context, details) => _box(context),
    stiffness: 900,
    child: const SizedBox(),
  );
  RawToaster(
    toastBuilder: (context, details) => _box(context),
    dampingRatio: 0.8,
    child: const SizedBox(),
  );
  RawPopover(
    anchorBuilder: (context, anchor) => _box(context),
    overlayBuilder: (context, info) => _box(context),
    dampingRatio: 0.9,
    stiffness: 1200,
  );
  RawPicker(
    columns: (selection) => const [],
    selection: const [],
    onChanged: (selection) {},
    itemExtent: 40,
    itemBuilder: (context, details) => _box(context),
    dampingRatio: 0.9,
    stiffness: 500,
  );
  RawSwipeActions(
    actionBuilder: (context, action, details) => _box(context),
    dampingRatio: 0.9,
    stiffness: 500,
    child: const SizedBox(),
  );
  RawChart(
    series: const [],
    builder: (context, details) => _box(context),
    semanticLabel: 'Revenue',
    dampingRatio: 0.9,
    stiffness: 300,
  );
  RawPieChart(
    slices: const [],
    builder: (context, details) => _box(context),
    semanticLabel: 'Spending',
    dampingRatio: 0.9,
    stiffness: 300,
  );
  RawContextMenu(
    menuChildren: const [],
    itemBuilder: (context, entry, level, states) => _box(context),
    surfaceBuilder: (context, info, items) => _box(context),
    dampingRatio: 0.9,
    stiffness: 1000,
    child: const SizedBox(),
  );
  const RawSelectPopover<int>(dampingRatio: 0.9, stiffness: 1000);
  const RawSelectPresentation<int>.popover(dampingRatio: 0.9, stiffness: 1000);
  RawTabController(length: 2, vsync: vsync, dampingRatio: 0.9, stiffness: 500);
  RawAdaptiveShell(
    destinations: const [],
    selectedIndex: 0,
    onDestinationSelected: (index) {},
    destinationBuilder: (context, destination, details) => _box(context),
    navigationBuilder: (context, details) => _box(context),
    dampingRatio: 0.9,
    stiffness: 500,
    body: const SizedBox(),
  );
  RawAdaptiveShell.branches(
    destinations: const [],
    selectedIndex: 0,
    onDestinationSelected: (index) {},
    destinationBuilder: (context, destination, details) => _box(context),
    navigationBuilder: (context, details) => _box(context),
    branches: const [],
    dampingRatio: 0.9,
    stiffness: 500,
  );
  RawModalRoute<void>(
    builder: (context, details) => _box(context),
    dampingRatio: 0.8,
    stiffness: 900,
    closeStiffness: 2000,
  );
  RawModalRoute<void>(
    builder: (context, details) => _box(context),
    closeDampingRatio: 0.9,
  );
  RawModalDialogRoute<void>(
    builder: (context, details) => _box(context),
    stiffness: 900,
    closeDampingRatio: 0.9,
    closeStiffness: 2000,
  );
  RawBottomSheetRoute<void>(
    builder: (context, details) => _box(context),
    dampingRatio: 0.9,
    stiffness: 500,
    closeStiffness: 900,
  );
  RawBottomSheetPage<void>(
    builder: (context, details) => _box(context),
    dampingRatio: 0.9,
    stiffness: 500,
  );
  RawSideSheetRoute<void>(
    builder: (context, sheet) => _box(context),
    stiffness: 500,
    closeDampingRatio: 0.9,
  );
  RawSheetRoute<void>(
    builder: (context) => _box(context),
    dampingRatio: 0.9,
    stiffness: 500,
  );
}
