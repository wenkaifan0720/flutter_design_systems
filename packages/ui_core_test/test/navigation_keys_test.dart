import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/navigation_keys.dart';

void main() {
  for (final mode in [RawNavigationMode.bar, RawNavigationMode.rail]) {
    final axis = mode.isHorizontal ? Axis.horizontal : Axis.vertical;
    testNavigationKeys(
      'a ${mode.name}',
      axis: axis,
      app: (labels, selected, onSelected) => WidgetsApp(
        color: const Color(0xFF000000),
        localizationsDelegates: RawWidgetsLocalizations.delegates,
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: RawNavigationGroup(
          mode: mode,
          selectedIndex: selected,
          count: labels.length,
          child: Flex(
            direction: axis,
            children: [
              for (final (i, label) in labels.indexed)
                RawNavigationItem(
                  index: i,
                  child: RawButton(
                    onPressed: () => onSelected(i),
                    builder: (context, states, _) => Text(label),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
