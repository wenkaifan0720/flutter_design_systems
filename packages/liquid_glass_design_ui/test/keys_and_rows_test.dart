// Letters typed in a menu, the keys of a slider and of lists, and what a screen reader can do with a row.
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/list_keys.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => GlassApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => GlassMenu(
      semanticLabel: 'Sort files',
      items: [
        for (final sort in items)
          GlassMenuItem(label: sort, onPressed: () => onChosen(sort)),
      ],
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Text('Sort files'),
      ),
    ),
  );

  // An iPhone's: with a Mac's sizes Page Up and Page Down go to its ends, as keys_by_hand_test has it.
  testSliderKeys(
    app: (home) => GlassApp(device: GlassDevice.mobile, home: home),
    slider: (value, onChanged) => GlassSlider(
      value: value,
      max: 100,
      step: 5,
      ticks: const [
        GlassSliderTick(0),
        GlassSliderTick(25),
        GlassSliderTick(50),
        GlassSliderTick(75),
        GlassSliderTick(100),
      ],
      semanticLabel: 'Volume',
      onChanged: onChanged,
    ),
  );

  testListKeys(
    app: app,
    list: (items, selected, onSelected) => GlassColumnList<String>(
      items: [
        for (final box in items) GlassColumnItem(value: box, title: Text(box)),
      ],
      value: selected,
      onChanged: onSelected,
    ),
  );

  testListKeys(
    app: app,
    list: (items, selected, onSelected) => GlassSidebar<String>(
      sections: [
        GlassSidebarSection(
          items: [
            for (final box in items)
              GlassSidebarItem(
                value: box,
                icon: const SizedBox.square(dimension: 16),
                label: Text(box),
              ),
          ],
        ),
      ],
      value: selected ?? '',
      onChanged: onSelected,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => GlassReorderableSection<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
      itemBuilder: (context, stop, grabber) => GlassListRow(
        title: Text(stop),
        subtitle: const Text('Make first'),
        trailing: grabber,
        onTap: () {},
      ),
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => GlassSwipeRow(
      endActions: [
        GlassSwipeAction(
          label: action,
          icon: const SizedBox(width: 20, height: 20),
          color: const Color(0xFF5856D6),
          onPressed: onAction,
        ),
      ],
      child: GlassListRow(
        title: Text(title),
        subtitle: const Text('Unread'),
        onTap: () {},
      ),
    ),
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) => GlassButton(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => GlassCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => GlassSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) => GlassListRow(title: const Text('Letters'), onTap: act),
    },
    again: {
      'number field': (act) => GlassNumberField(
        value: 2,
        onChanged: (_) => act(),
        semanticLabel: 'Guests',
      ),
      'stepper': (act) => GlassStepper(
        value: 2,
        onChanged: (_) => act(),
        semanticLabel: 'Guests',
      ),
      'button that repeats': (act) => GlassButton(
        onPressed: act,
        repeats: true,
        child: const Text('Later'),
      ),
    },
    keys: const {'button that repeats': LogicalKeyboardKey.space},
  );
}
