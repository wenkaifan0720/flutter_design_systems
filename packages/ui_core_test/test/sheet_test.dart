// The check of a sheet's place passes a sheet that stands in the middle of a wide
// window and follows it, and names one that stays at the bottom. The one beside a
// sheet passes one that ends at its sides, and the one of a sheet over a bar a
// sheet that covers ui_core's own shell.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/sheet.dart';

import 'behaviour_harness.dart';

Widget _panel(RawBottomSheetDetails details, Widget child) => Align(
  alignment: Alignment.bottomCenter,
  heightFactor: 1,
  child: Container(
    // The same widgets in both forms, so that what is in them stays.
    width: details.isDialog ? 400 : double.infinity,
    color: const Color(0xFFFFFFFF),
    padding: const EdgeInsets.all(20),
    child: SingleChildScrollView(
      controller: details.scrollController,
      child: child,
    ),
  ),
);

void main() {
  void open(BuildContext context, WidgetBuilder builder, double? dialogFrom) =>
      Navigator.of(context).push(
        RawBottomSheetRoute<void>(
          dialogFrom: dialogFrom,
          builder: (context, details) => _panel(details, builder(context)),
        ),
      );

  testSheetPlace(
    app: harness,
    open: (context, builder) => open(context, builder, 600),
    openAtFoot: (context, builder) => open(context, builder, null),
    field: (controller, focus) => RawTextField(
      controller: controller,
      focusNode: focus,
      style: const TextStyle(fontSize: 14, color: Color(0xFF000000)),
      cursorColor: const Color(0xFF000000),
    ),
  );

  testBesideSheet(
    app: harness,
    open: (context, builder) => Navigator.of(context).push(
      RawBottomSheetRoute<void>(
        constraints: const BoxConstraints(maxWidth: 560),
        builder: (context, details) => _panel(details, builder(context)),
      ),
    ),
  );

  void cover(BuildContext context, WidgetBuilder builder) =>
      Navigator.of(context).push(
        RawBottomSheetRoute<void>(
          coversNavigationBar: true,
          builder: (context, details) =>
              _panel(details, SafeArea(top: false, child: builder(context))),
        ),
      );
  testSheetOverBar(
    // Under a toaster a sheet knows of the bar, and without the word it would
    // stand on it.
    app: (home) => harness(
      home,
      wrap: (context, navigator) => RawToaster(
        toastBuilder: (context, details) => Text(details.toast.message),
        child: navigator!,
      ),
    ),
    overBar: (body) => RawAdaptiveShell(
      mode: RawNavigationMode.bar,
      destinations: const [
        RawNavigationDestination(label: 'Today', icon: SizedBox()),
        RawNavigationDestination(label: 'Tasks', icon: SizedBox()),
      ],
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      destinationBuilder: (context, destination, details) =>
          Text(destination.label),
      navigationBuilder: (context, details) =>
          SizedBox(height: 64, child: Row(children: details.destinations)),
      body: body,
    ),
    open: cover,
    openActions: (context, rows) => cover(
      context,
      (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in rows) SizedBox(height: 44, child: Text(row)),
        ],
      ),
    ),
  );
}
