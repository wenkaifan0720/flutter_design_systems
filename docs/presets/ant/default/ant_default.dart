// Ant Design as it ships.
// Add the package first: flutter pub add ant_design_ui
import 'package:ant_design_ui/ant_design_ui.dart';

void main() => runApp(
  AntApp(
    theme: AntThemeData.light(),
    darkTheme: AntThemeData.dark(),
    home: const Center(child: Text('Hello')),
  ),
);
