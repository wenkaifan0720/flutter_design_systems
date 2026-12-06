// The gradient helpers neumorphism_ui 4.0.0 renamed, each used once; dart fix renames them (gradients.dart.expect).
import 'package:neumorphism_ui/neumorphism_parts.dart';

void gradients(Rect box, List<Color> colors) {
  cssLinear(box, 135, colors);
  cssRadial(box, 0.3, 0.3, colors);
}
