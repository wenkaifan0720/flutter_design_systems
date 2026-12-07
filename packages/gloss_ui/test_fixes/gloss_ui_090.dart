// Each ui_core name 0.9.0 renamed, used once through Gloss's parts library (gloss_parts.dart carries ui_core);
// dart fix renames it (gloss_ui_090.dart.expect).
import 'package:gloss_ui/gloss_parts.dart';

RadioGroupKeyboardFix? x0;
RawTooltipFocusFix? x1;
TapTargetPadding? x2;
RoutePresentation? x3;
RoutePresentationScope? x4;

Widget form() => RawForm(onSubmit: () {}, child: const SizedBox());

void focus(RawFocusShown shown) => shown.focused(true);
