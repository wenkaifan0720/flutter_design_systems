// testMessageInView on a field drawn here, its button under its words.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/message_in_view.dart';

Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  builder: (context, _) => Overlay.wrap(child: child),
);

Widget _field(TextEditingController words) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    RawTextField(controller: words, minLines: 1, maxLines: 6),
    const SizedBox(height: 56),
  ],
);

void main() {
  testMessageInView(
    app: _app,
    messageFields: {
      'message field': (words) => RawWholeInView(child: _field(words)),
    },
  );
}
