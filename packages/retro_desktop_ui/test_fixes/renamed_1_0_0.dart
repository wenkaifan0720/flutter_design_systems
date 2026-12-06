// Each name retro_desktop_ui 1.0.0 renamed or folded, used once; dart fix moves it (renamed_1_0_0.dart.expect).
import 'package:retro_desktop_ui/retro_desktop_parts.dart';

dynamic any;

void constructors() {
  RetroDesktopRangeSlider(values: any, semanticFormatterCallback: any);
  RetroDesktopInput(hintText: any, onChanged: any);
}

void hosts(RetroDesktopHost host) {
  RetroDesktopHost(light: any, dark: any, child: any);
  any = host.light;
  any = host.dark;
}

void getters(RetroDesktopRangeSlider range, RetroDesktopInput input) {
  any = range.semanticFormatterCallback;
  any = input.hintText;
}
