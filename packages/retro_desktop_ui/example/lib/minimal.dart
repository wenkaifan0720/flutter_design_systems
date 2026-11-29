import 'package:material_ui/material_ui.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() => runApp(
  MaterialApp(
    builder: (context, child) => RetroDesktopHost(child: child!),
    home: const RetroDesktopScaffold(
      appBar: RetroDesktopAppBar(title: 'Books'),
      body: RetroDesktopListTile(title: 'Stoner'),
    ),
  ),
);
