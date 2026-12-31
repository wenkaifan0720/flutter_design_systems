// testToast on ui_core's RawToaster with toasts drawn as plainly as they can
// be: a design system that adds nothing passes.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/toast.dart';

Widget _app(Widget home, {BoxConstraints? constraints}) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  pageRouteBuilder: <T>(settings, builder) =>
      PageRouteBuilder<T>(pageBuilder: (context, _, _) => builder(context)),
  builder: (context, navigator) => RawToaster(
    constraints: constraints ?? const BoxConstraints(maxWidth: 560),
    toastBuilder: (context, details) => Row(
      children: [
        Expanded(child: Text(details.toast.message)),
        if (details.toast.actionLabel case final action?)
          RawButton(
            onPressed: details.runAction,
            builder: (context, states, _) => Text(action),
          ),
      ],
    ),
    child: navigator!,
  ),
  home: home,
);

void _show(BuildContext context, String message, String action) =>
    RawToaster.of(context)
        .show(RawToast(message: message, actionLabel: action, onAction: () {}));

void _showWithoutAction(BuildContext context, String message) =>
    RawToaster.of(context).show(RawToast(message: message));

void main() {
  testToast(app: _app, show: _show, showWithoutAction: _showWithoutAction);

  // A bar across a phone, and one width on a computer.
  testToast(
    app: (home) =>
        _app(home, constraints: const BoxConstraints.tightFor(width: 640)),
    show: _show,
    showWithoutAction: _showWithoutAction,
    oneWidth: (window) => true,
  );
}
