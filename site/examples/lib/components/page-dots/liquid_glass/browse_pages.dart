import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class BrowsePages extends StatefulWidget {
  const BrowsePages({super.key});

  @override
  State<BrowsePages> createState() => _BrowsePagesState();
}

class _BrowsePagesState extends State<BrowsePages> {
  int page = 0;
  static const titles = ['Cover', 'Notes', 'Credits'];

  @override
  Widget build(BuildContext context) {
    // The dots are white, for a photo under them; on a plain page they take the text's colour.
    final ink = DefaultTextStyle.of(context).style.color!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(titles[page]),
        const SizedBox(height: 12),
        GlassPageDots(
          count: titles.length,
          index: page,
          color: ink.withValues(alpha: 0.3),
          currentColor: ink,
          semanticLabel: 'Page',
          onChanged: (next) => setState(() => page = next),
        ),
      ],
    );
  }
}
