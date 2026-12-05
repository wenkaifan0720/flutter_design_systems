// The change ui_core 3.0.0 makes that dart fix can make, used once; dart fix makes it (shell_insets.dart.expect).
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

Widget page(Widget child) => ShellInsets(bottomInset: 80, child: child);

double inset(BuildContext context) => ShellInsets.of(context);
