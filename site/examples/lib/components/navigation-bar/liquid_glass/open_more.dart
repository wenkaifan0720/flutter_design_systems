import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class OpenMore extends StatefulWidget {
  const OpenMore({super.key});

  @override
  State<OpenMore> createState() => _OpenMoreState();
}

class _OpenMoreState extends State<OpenMore> {
  static const tabs = [
    GlassTab(label: 'Today', icon: Icon(CupertinoIcons.house_fill)),
    GlassTab(label: 'Walks', icon: Icon(CupertinoIcons.map_fill)),
    GlassTab(label: 'Photos', icon: Icon(CupertinoIcons.photo_fill)),
    GlassTab(label: 'Friends', icon: Icon(CupertinoIcons.person_2_fill)),
    GlassTab(label: 'Saved', icon: Icon(CupertinoIcons.bookmark_fill)),
    GlassTab(label: 'Settings', icon: Icon(CupertinoIcons.gear_solid)),
  ];
  int place = 0;
  bool more = false;

  void open(int next) => setState(() {
    place = next;
    more = false;
  });

  // More is for a phone's bar: with a Mac's sizes all the tabs are in it.
  @override
  Widget build(BuildContext context) => GlassDeviceScope(
    device: GlassDevice.mobile,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          SizedBox(
            height: 160,
            child: more
                ? GlassList(
                    children: [
                      GlassListSection(
                        children: [
                          for (
                            var i = GlassTabBar.shownOf(tabs);
                            i < tabs.length;
                            i++
                          )
                            GlassListRow(
                              title: Text(tabs[i].label),
                              accessory: GlassRowAccessory.chevron,
                              onTap: () => open(i),
                            ),
                        ],
                      ),
                    ],
                  )
                : Center(child: Text('${tabs[place].label} page')),
          ),
          GlassTabBar(
            tabs: tabs,
            index: place,
            onChanged: open,
            more: GlassMoreTab(
              open: more,
              onPressed: () => setState(() => more = true),
            ),
          ),
        ],
      ),
    ),
  );
}
