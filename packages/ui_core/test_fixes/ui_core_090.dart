// Each name and member ui_core 0.9.0 renamed, used once; dart fix renames it (ui_core_090.dart.expect).
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

RadioGroupKeyboardFix? x0;
RawTooltipFocusFix? x1;
TapTargetPadding? x2;
RoutePresentation? x3;
RoutePresentationScope? x4;

Widget form() => RawForm(onSubmit: () {}, child: const SizedBox());

void focus(RawFocusShown shown) => shown.focused(true);
