import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;

  static const pages = [
    ['Meet at the west entrance.', 'Bring the route note.'],
    ['Recent: west entrance'],
  ];

  // A tab bar upright at the side of a tablet's or a desktop's window, as high as the page beside it: there it has the corners of the cards.
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassTabBar.rail(
          semanticLabel: 'Destinations',
          index: selected,
          onChanged: (next) => setState(() => selected = next),
          leading: Icon(
            CupertinoIcons.compass_fill,
            size: 30,
            color: GlassScope.accentOf(context),
            semanticLabel: 'Riverside Walks',
          ),
          trailing: const GlassAvatar(
            initials: 'AL',
            size: 32,
            semanticLabel: 'Ana Lee',
          ),
          tabs: const [
            GlassTab(label: 'Home', icon: Icon(CupertinoIcons.house_fill)),
            GlassTab(label: 'Search', icon: Icon(CupertinoIcons.search)),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ListView(
            children: [
              Text(
                selected == 0 ? 'Home page' : 'Search page',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final line in pages[selected]) ...[
                const SizedBox(height: 12),
                GlassCard(child: Text(line)),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}
