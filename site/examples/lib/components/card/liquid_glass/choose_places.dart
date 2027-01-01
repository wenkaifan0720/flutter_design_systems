import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ChoosePlaces extends StatefulWidget {
  const ChoosePlaces({super.key});

  @override
  State<ChoosePlaces> createState() => _ChoosePlacesState();
}

class _ChoosePlacesState extends State<ChoosePlaces> {
  static const places = [
    'Harbour',
    'Market',
    'Old town',
    'Lighthouse',
    'Museum',
    'Station',
  ];
  Set<String> chosen = {'Market'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 560),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RawListSelection<String>(
          values: places,
          selected: chosen,
          multiple: true,
          grid: true,
          frameBuilder: (context) => const GlassSelectionFrame(),
          labelOf: (place) => place,
          onChanged: (now) => setState(() => chosen = now),
          child: GridView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 180,
              mainAxisExtent: 84,
              mainAxisSpacing: 24,
              crossAxisSpacing: 24,
            ),
            children: [
              for (final place in places)
                RawListSelectionItem<String>(
                  value: place,
                  // A screen reader hears which are chosen.
                  builder: (context, card) => MergeSemantics(
                    child: Semantics(
                      selected: card.selected,
                      child: GlassCard(
                        focusNode: card.focusNode,
                        onPressed: card.press,
                        child: Row(
                          children: [
                            Expanded(child: Text(place)),
                            if (card.selected)
                              Icon(
                                CupertinoIcons.check_mark_circled_solid,
                                size: 20,
                                color: GlassScope.accentOf(context),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Text(chosen.isEmpty ? 'No place chosen' : 'Chosen: ${chosen.length}'),
      ],
    ),
  );
}
