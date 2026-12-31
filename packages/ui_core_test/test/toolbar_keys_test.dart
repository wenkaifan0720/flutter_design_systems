import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart' show tearDownAll;
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() {
  final typed = TextEditingController();
  final focus = FocusNode();
  tearDownAll(() {
    typed.dispose();
    focus.dispose();
  });
  testToolbarKeys(
    app: (home) => WidgetsApp(
      color: const Color(0xFFFFFFFF),
      textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: home,
    ),
    toolbar: (children) => RawToolbar(
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    ),
    button: (label, onPressed) => RawButton(
      onPressed: onPressed,
      builder: (context, states, _) => SizedBox(height: 40, child: Text(label)),
    ),
    controls: {
      'a text field': EditableText(
        controller: typed,
        focusNode: focus,
        style: const TextStyle(fontSize: 14),
        cursorColor: const Color(0xFF000000),
        backgroundCursorColor: const Color(0xFF808080),
      ),
      'a slider': RawSlider(
        value: 0.5,
        onChanged: (_) {},
        semanticLabel: 'Size',
        thumbSize: const Size.square(20),
        trackBuilder: (context, details) => const SizedBox(height: 4),
        thumbBuilder: (context, details) => const SizedBox(),
      ),
      'segments': RawSegmentedButton<String>(
        options: const ['Day', 'Week'],
        selected: const {'Day'},
        onSelectionChanged: (_) {},
        itemBuilder: (context, value, states) =>
            SizedBox(height: 40, child: Text(value)),
      ),
    },
  );
}
