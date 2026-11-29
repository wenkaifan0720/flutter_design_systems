// Each ui_core name 0.9.0 renamed, used once through Expressive's libraries; dart fix renames it
// (material_expressive_ui_090.dart.expect).
import 'package:material_expressive_ui/material_expressive_host.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

RawRadioGroupTraversal? x0;
RawTooltipFocusTrigger? x1;
RawTapTargetPadding? x2;
RawRoutePresentation? x3;
RawRoutePresentationScope? x4;

Widget form() => RawForm(onSubmit: () {}, child: const SizedBox());

void focus(RawFocusShown shown) => shown.focused(true);
