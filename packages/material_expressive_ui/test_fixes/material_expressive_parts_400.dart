// Each parts-library name 4.0.0 renamed, used once; dart fix renames it
// (material_expressive_parts_400.dart.expect).
import 'package:material_expressive_ui/material_expressive_parts.dart';

String? words(Widget child) => expressiveSlotText(child);

Widget lettered(Widget child, TextStyle style) =>
    expressiveTextSlot(child, style: style);

Widget label(Widget child) => expressiveFaceLabel(child);

BoxConstraints bounds() => expressiveFaceBounds(const Size(64, 56));

Widget squeeze(Widget child) =>
    ExpressiveSqueezeFloorScope(floor: 24, child: child);

DisplayFormat? shownFormat;

Object corner() => ShapeTokens.cornerValueMedium;

Widget worded(BuildContext context, Widget child) =>
    withPlatformWords(context, child);

Object geometry() => predictiveBackGeometry;

double ring() => insetOuterWidth + insetInnerInset + insetInnerWidth;
