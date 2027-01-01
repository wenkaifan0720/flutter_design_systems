import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ChooseMessages extends StatefulWidget {
  const ChooseMessages({super.key});

  @override
  State<ChooseMessages> createState() => _ChooseMessagesState();
}

class _ChooseMessagesState extends State<ChooseMessages> {
  static const messages = [
    ('Ada', 'The keys are with the neighbour'),
    ('Ben', 'Lunch on Friday?'),
    ('Carla', 'Photos from the lake'),
    ('Elif', 'The train leaves at 8:10'),
    ('Jonas', 'Your parcel is here'),
    ('Mia', 'Thank you for the book'),
    ('Tom', 'Notes of the meeting'),
  ];
  Set<String> chosen = {};
  bool editing = false;

  void edit(bool on) => setState(() {
    editing = on;
    chosen = {};
  });

  // As on a phone. A finger and the mouse both draw along the circles.
  @override
  Widget build(BuildContext context) => GlassDeviceScope(
    device: GlassDevice.mobile,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: SizedBox(
        height: 380,
        child: RawListSelection<String>(
          values: [for (final (name, _) in messages) name],
          selected: chosen,
          multiple: true,
          editing: editing,
          // Two fingers on the rows begin it as well.
          onEditingChanged: edit,
          onChanged: (now) => setState(() => chosen = now),
          child: GlassBarRoom(
            bar: GlassNavigationBar(
              title: Text(editing ? '${chosen.length} chosen' : 'Messages'),
              trailing: [
                GlassButtonGroup(
                  items: [
                    GlassBarItem(
                      label: Text(editing ? 'Done' : 'Edit'),
                      onPressed: () => edit(!editing),
                    ),
                  ],
                ),
              ],
            ),
            builder: (context, top) => GlassList(
              padding: EdgeInsets.only(top: top, bottom: 20),
              children: [
                GlassListSection(
                  children: [
                    for (final (name, words) in messages)
                      RawListSelectionItem<String>(
                        value: name,
                        builder: (context, row) => GlassListRow(
                          title: Text(name),
                          subtitle: Text(words),
                          focusNode: row.focusNode,
                          onTap: row.editing ? row.press : null,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
