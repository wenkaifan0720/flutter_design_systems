// 2.0.0: TermToggleGroup takes no selectFollowsFocus.
import 'package:terminal_ui/terminal_ui.dart';

Widget period(Set<String> v, ValueChanged<Set<String>> set) =>
    TermToggleGroup<String>(
      options: const ['day', 'week'],
      selected: v,
      selectFollowsFocus: true,
      labelOf: (s) => s,
      onSelectionChanged: set,
    );
