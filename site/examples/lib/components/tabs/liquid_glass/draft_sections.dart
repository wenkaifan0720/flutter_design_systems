import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class DraftSections extends StatefulWidget {
  const DraftSections({super.key});

  @override
  State<DraftSections> createState() => _DraftSectionsState();
}

class _DraftSectionsState extends State<DraftSections> {
  int selected = 0;

  // A page's own sections are a segmented control on iOS; the tab bar is for the app's places.
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassSegmentedControl<int>(
          semanticLabel: 'Draft sections',
          tabs: true,
          value: selected,
          onChanged: (index) => setState(() => selected = index),
          children: const {0: Text('Overview'), 1: Text('Activity')},
        ),
        const SizedBox(height: 16),
        Text(selected == 0 ? 'Private draft' : 'Created today'),
      ],
    ),
  );
}
