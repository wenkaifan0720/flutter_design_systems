import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class JumpToLetter extends StatelessWidget {
  const JumpToLetter({super.key});

  static const people = {
    'A': ['Ada', 'Amir', 'Anna'],
    'B': ['Ben', 'Bo'],
    'C': ['Carla', 'Chen', 'Cleo'],
    'E': ['Elif', 'Emma'],
    'J': ['Jan', 'Jonas', 'Jun'],
    'L': ['Lena', 'Luis'],
    'M': ['Marta', 'Mia', 'Milo'],
    'S': ['Sam', 'Sofia'],
    'T': ['Tariq', 'Tom'],
    'Y': ['Yara', 'Yuki'],
  };

  // The index is for a finger: with a Mac's sizes a list has none.
  @override
  Widget build(BuildContext context) => GlassDeviceScope(
    device: GlassDevice.mobile,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: SizedBox(
        height: 380,
        child: GlassList(
          children: [
            for (final MapEntry(key: letter, value: names) in people.entries)
              GlassListSection(
                indexLabel: letter,
                header: Text(letter),
                children: [
                  for (final name in names) GlassListRow(title: Text(name)),
                ],
              ),
          ],
        ),
      ),
    ),
  );
}
