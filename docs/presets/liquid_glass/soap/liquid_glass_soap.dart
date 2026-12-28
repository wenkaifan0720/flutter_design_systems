// Soap bubble, a preset of Liquid Glass.
// Add the package first: flutter pub add liquid_glass_design_ui
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadGlass();
  runApp(
    const GlassApp(
      style: GlassStyle.soapBubble,
      home: Center(child: Text('Hello')),
    ),
  );
}
