import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class WindowTitleBar extends StatefulWidget {
  const WindowTitleBar({super.key});
  @override
  State<WindowTitleBar> createState() => _WindowTitleBarState();
}

class _WindowTitleBarState extends State<WindowTitleBar> {
  bool maximized = false;
  String asked = 'Nothing yet';

  void ask(String what) => setState(() => asked = what);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Fluent2TitleBar(
        icon: const Icon(Fluent2Icons.mail),
        title: const Text('Northwind Mail'),
        content: Fluent2SearchBox(onChanged: (_) {}),
        // In an app: the functions of a plugin, such as window_manager.
        onMove: () => ask('Move the window'),
        onMinimize: () => ask('Minimize the window'),
        onMaximize: () {
          maximized = !maximized;
          ask(maximized ? 'Fill the screen' : 'Give the window its size back');
        },
        maximized: maximized,
        onClose: () => ask('Close the window'),
      ),
      const SizedBox(height: 12),
      Text(asked),
    ],
  );
}
