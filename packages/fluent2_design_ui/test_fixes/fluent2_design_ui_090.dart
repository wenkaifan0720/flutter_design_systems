// Each ui_core name 0.9.0 renamed, used once through Fluent 2's libraries; dart fix renames it
// (fluent2_design_ui_090.dart.expect).
import 'package:fluent2_design_ui/fluent2_design_host.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

RawRadioGroupTraversal? x0;
RawTooltipFocusTrigger? x1;
RawTapTargetPadding? x2;
RawRoutePresentation? x3;
RawRoutePresentationScope? x4;

Widget form() => RawForm(onSubmit: () {}, child: const SizedBox());

void focus(RawFocusShown shown) => shown.focused(true);
