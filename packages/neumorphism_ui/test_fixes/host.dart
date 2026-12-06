// NeumorphicHost's names before neumorphism_ui 0.8.0 gave it Material's theme names; dart fix renames them
// (host.dart.expect).
import 'package:neumorphism_ui/neumorphism_ui.dart';

dynamic any;

void constructors() {
  NeumorphicHost(light: any, darkData: any, child: any);
}

void fields(NeumorphicHost host) {
  host.light;
  host.darkData;
}
