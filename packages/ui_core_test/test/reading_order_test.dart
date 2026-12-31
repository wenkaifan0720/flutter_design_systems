// testBarReadFirst passes for an app bar above a page, and for one over a page that is a container of its own.
import 'package:flutter/widgets.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  Widget app(Widget home) =>
      WidgetsApp(color: const Color(0xFF000000), builder: (context, _) => home);
  Widget bar(String title, List<Widget> actions) => SizedBox(
    height: 56,
    child: Row(
      children: [
        Expanded(child: Text(title)),
        ...actions,
      ],
    ),
  );

  testBarReadFirst(
    app: app,
    page: (title, actions, body) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        bar(title, actions),
        Expanded(child: SingleChildScrollView(child: body)),
      ],
    ),
  );

  testBarReadFirst(
    app: app,
    page: (title, actions, body) => Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.only(top: 56),
          child: body,
        ),
        Align(
          alignment: Alignment.topCenter,
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            child: bar(title, actions),
          ),
        ),
      ],
    ),
  );
}
