/// The menus group's demo: the segmented Expressive menu inline — standard
/// groups with labels, shortcuts, dividers, supporting text and a disabled
/// item, the selectable check and radio items, the vibrant menu on the
/// hero — then the live anchors: a tap menu with a submenu, a hold-for
/// context menu, a controlled menu and the popover.
library;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import '../kit.dart';

/// The menus group's demo, in [brightness].
Widget kitMenusDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Menus',
  sections: const <Widget>[
    _Standard(),
    _Selectable(),
    _Vibrant(),
    _Live(),
    _Popover(),
    _MultiSelect(),
    _MenuBars(),
  ],
);

/// A menu surface at its own width, not stretched across the page.
Widget _inline(Widget menu) =>
    Align(alignment: AlignmentDirectional.centerStart, child: menu);

class _Standard extends StatelessWidget {
  const _Standard();

  @override
  Widget build(BuildContext context) => kitSection(
    'Standard',
    children: <Widget>[
      _inline(
        ExpressiveMenuSurface(
          groups: <ExpressiveMenuGroup>[
            ExpressiveMenuGroup(<ExpressiveMenuEntry>[
              ExpressiveMenuItem(
                Text('Copy'),
                icon: Icon(ExpressiveSymbols.contentCopy),
                trailingText: Text(_shortcut(context, LogicalKeyboardKey.keyC)),
                onPressed: () {},
              ),
              ExpressiveMenuItem(
                Text('Paste'),
                icon: Icon(ExpressiveSymbols.draft),
                trailingText: Text(_shortcut(context, LogicalKeyboardKey.keyV)),
              ),
              ExpressiveMenuItem(
                Text('Select all'),
                icon: Icon(ExpressiveSymbols.checklist),
                trailingText: Text(_shortcut(context, LogicalKeyboardKey.keyA)),
                onPressed: () {},
              ),
            ], label: Text('Edit')),
            ExpressiveMenuGroup(<ExpressiveMenuEntry>[
              ExpressiveMenuItem(
                Text('Share'),
                icon: Icon(ExpressiveSymbols.share),
                supportingText: Text('Send a link to anyone'),
                onPressed: () {},
              ),
              const ExpressiveMenuDivider(),
              ExpressiveMenuItem(
                Text('Open in new window'),
                icon: Icon(ExpressiveSymbols.openInNew),
                onPressed: () {},
              ),
            ]),
          ],
        ),
      ),
    ],
  );
}

class _Selectable extends StatefulWidget {
  const _Selectable();

  @override
  State<_Selectable> createState() => _SelectableState();
}

class _SelectableState extends State<_Selectable> {
  String _sort = 'Date';
  bool _hidden = false;
  bool _grid = true;

  @override
  Widget build(BuildContext context) => kitSection(
    'Selectable items',
    children: <Widget>[
      _inline(
        ExpressiveMenuSurface(
          groups: <ExpressiveMenuGroup>[
            ExpressiveMenuGroup(<ExpressiveMenuEntry>[
              for (final (name, icon) in <(String, IconData)>[
                ('Date', ExpressiveSymbols.calendarToday),
                ('Name', ExpressiveSymbols.sort),
                ('Size', ExpressiveSymbols.barChart),
              ])
                ExpressiveMenuRadioItem(
                  Text(name),
                  icon: Icon(icon),
                  selected: _sort == name,
                  onSelected: () => setState(() => _sort = name),
                ),
            ], label: Text('Sort by')),
            ExpressiveMenuGroup(<ExpressiveMenuEntry>[
              ExpressiveMenuCheckItem(
                Text('Show hidden files'),
                icon: Icon(ExpressiveSymbols.visibility),
                value: _hidden,
                onChanged: (v) => setState(() => _hidden = v),
              ),
              ExpressiveMenuCheckItem(
                Text('Grid view'),
                icon: Icon(ExpressiveSymbols.gridView),
                value: _grid,
                onChanged: (v) => setState(() => _grid = v),
              ),
            ], label: Text('View')),
          ],
        ),
      ),
    ],
  );
}

class _Vibrant extends StatelessWidget {
  const _Vibrant();

  @override
  Widget build(BuildContext context) => kitSection(
    'Vibrant, the hero moment',
    children: <Widget>[
      _inline(
        ExpressiveHeroMoment(
          label: 'photo actions',
          child: ExpressiveMenuSurface(
            vibrant: true,
            groups: <ExpressiveMenuGroup>[
              ExpressiveMenuGroup(<ExpressiveMenuEntry>[
                ExpressiveMenuItem(
                  Text('Favourite'),
                  icon: Icon(ExpressiveSymbols.favorite),
                  onPressed: () {},
                ),
                ExpressiveMenuItem(
                  Text('Add to album'),
                  icon: Icon(ExpressiveSymbols.photoLibrary),
                  onPressed: () {},
                ),
              ]),
              ExpressiveMenuGroup(<ExpressiveMenuEntry>[
                ExpressiveMenuItem(
                  Text('Delete'),
                  icon: Icon(ExpressiveSymbols.delete),
                  onPressed: () {},
                ),
              ]),
            ],
          ),
        ),
      ),
    ],
  );
}

/// A demo trigger: a pill on the tonal container. The buttons family is its
/// own item; this demo keeps to what the menus family and the foundations
/// provide.
class _Trigger extends StatelessWidget {
  const _Trigger(this.label, {required this.icon, this.onPressed});

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    return ExpressivePressable(
      shapes: ExpressivePressShapes.all(t.shapes.full),
      motion: ExpressiveMotionKey.fastSpatial,
      color: t.colors.secondaryContainer,
      contentColor: t.colors.onSecondaryContainer,
      // A live button even when only a long press or a secondary click
      // answers it (the context menu's trigger): hover, press and keyboard
      // focus show on it as on any button.
      onPressed: onPressed ?? () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ExpressiveSpacing.s16,
          vertical: ExpressiveSpacing.s12,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ExpressiveIcon(icon),
            const SizedBox(width: ExpressiveSpacing.s8),
            Flexible(child: Text(label, style: t.type.labelLarge)),
          ],
        ),
      ),
    );
  }
}

class _Live extends StatefulWidget {
  const _Live();

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  final ExpressiveMenuController _controller = ExpressiveMenuController();
  String _last = 'Nothing chosen yet';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _chose(String what) => setState(() => _last = 'Chose $what');

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    return kitSection(
      'Live menus',
      children: <Widget>[
        Wrap(
          spacing: kitGap,
          runSpacing: kitGap,
          children: <Widget>[
            ExpressiveMenu(
              label: 'Project',
              groups: <ExpressiveMenuGroup>[
                ExpressiveMenuGroup(<ExpressiveMenuEntry>[
                  ExpressiveMenuItem(
                    Text('Rename'),
                    icon: Icon(ExpressiveSymbols.edit),
                    onPressed: () => _chose('Rename'),
                  ),
                  ExpressiveMenuItem(
                    Text('Duplicate'),
                    icon: Icon(ExpressiveSymbols.contentCopy),
                    onPressed: () => _chose('Duplicate'),
                  ),
                  ExpressiveMenuSubmenu(
                    Text('Move to'),
                    icon: Icon(ExpressiveSymbols.folder),
                    groups: <ExpressiveMenuGroup>[
                      ExpressiveMenuGroup(<ExpressiveMenuEntry>[
                        for (final place in <String>['Inbox', 'Work', 'Home'])
                          ExpressiveMenuItem(
                            Text(place),
                            onPressed: () => _chose('Move to $place'),
                          ),
                      ]),
                    ],
                  ),
                ]),
                ExpressiveMenuGroup(<ExpressiveMenuEntry>[
                  ExpressiveMenuItem(
                    Text('Archive'),
                    icon: Icon(ExpressiveSymbols.archive),
                    onPressed: () => _chose('Archive'),
                  ),
                ]),
              ],
              builder: (context, menu) => _Trigger(
                'Menu',
                icon: ExpressiveSymbols.moreVert,
                onPressed: menu.toggle,
              ),
            ),
            ExpressiveMenu(
              trigger: ExpressiveMenuTrigger.longPress,
              label: 'Message',
              entries: <ExpressiveMenuEntry>[
                ExpressiveMenuItem(
                  Text('Reply'),
                  icon: Icon(ExpressiveSymbols.reply),
                  onPressed: () => _chose('Reply'),
                ),
                ExpressiveMenuItem(
                  Text('Pin'),
                  icon: Icon(ExpressiveSymbols.pushPin),
                  onPressed: () => _chose('Pin'),
                ),
              ],
              child: const _Trigger(
                'Hold for context menu',
                icon: ExpressiveSymbols.chatBubble,
              ),
            ),
            ExpressiveMenu(
              controller: _controller,
              position: ExpressiveMenuPosition.end,
              entries: <ExpressiveMenuEntry>[
                ExpressiveMenuItem(
                  Text('Refresh'),
                  icon: Icon(ExpressiveSymbols.refresh),
                  onPressed: () => _chose('Refresh'),
                ),
              ],
              builder: (context, menu) => _Trigger(
                'Controlled',
                icon: ExpressiveSymbols.tune,
                onPressed: _controller.toggle,
              ),
            ),
          ],
        ),
        Text(_last, style: TextStyle(color: t.colors.onSurfaceVariant)),
      ],
    );
  }
}

class _Popover extends StatelessWidget {
  const _Popover();

  @override
  Widget build(BuildContext context) => kitSection(
    'Popover',
    children: <Widget>[
      _inline(const ExpressivePopoverSurface(child: _PopoverBody())),
      Wrap(
        spacing: ExpressiveSpacing.s12,
        runSpacing: ExpressiveSpacing.s12,
        children: <Widget>[
          ExpressivePopover(
            label: 'Storage',
            content: (context) => const _PopoverBody(),
            builder: (context, popover) => _Trigger(
              'Show popover',
              icon: ExpressiveSymbols.info,
              onPressed: popover.toggle,
            ),
          ),
          // The same popover raised from code, against the trigger's box.
          Builder(
            builder: (context) => _Trigger(
              'Show from code',
              icon: ExpressiveSymbols.info,
              onPressed: () => showExpressivePopover(
                context,
                label: 'Storage',
                builder: (context) => const _PopoverBody(),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

class _PopoverBody extends StatelessWidget {
  const _PopoverBody();

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('Storage', style: t.type.titleMedium),
        const SizedBox(height: ExpressiveSpacing.s4),
        Text(
          '12.4 GB of 15 GB used.\nPhotos take the most room.',
          style: t.type.bodyMedium.copyWith(color: t.colors.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// An open menu: edit actions with their shortcuts, one disabled.
Widget kitSpecimenMenuEdit() => Builder(
  builder: (context) => Center(
    child: ExpressiveMenuSurface(
      groups: <ExpressiveMenuGroup>[
        ExpressiveMenuGroup(<ExpressiveMenuEntry>[
          ExpressiveMenuItem(
            Text('Copy'),
            icon: Icon(ExpressiveSymbols.contentCopy),
            trailingText: Text(_shortcut(context, LogicalKeyboardKey.keyC)),
            onPressed: () {},
          ),
          ExpressiveMenuItem(
            Text('Paste'),
            icon: Icon(ExpressiveSymbols.draft),
            trailingText: Text(_shortcut(context, LogicalKeyboardKey.keyV)),
          ),
          ExpressiveMenuItem(
            Text('Select all'),
            icon: Icon(ExpressiveSymbols.checklist),
            trailingText: Text(_shortcut(context, LogicalKeyboardKey.keyA)),
            onPressed: () {},
          ),
        ]),
      ],
    ),
  ),
);

const List<ExpressiveSelectOption<String>> _topics =
    <ExpressiveSelectOption<String>>[
      ExpressiveSelectOption('design', 'Design'),
      ExpressiveSelectOption('research', 'Research'),
      ExpressiveSelectOption('writing', 'Writing'),
      ExpressiveSelectOption('photography', 'Photography'),
      ExpressiveSelectOption('travel', 'Travel'),
    ];

class _MultiSelect extends StatefulWidget {
  const _MultiSelect();

  @override
  State<_MultiSelect> createState() => _MultiSelectState();
}

class _MultiSelectState extends State<_MultiSelect> {
  List<String> _chosen = <String>['design', 'writing'];

  @override
  Widget build(BuildContext context) => kitSection(
    'Multi-select · chips in the field, type to filter',
    children: <Widget>[
      // The field's visible label comes from the form field around it (the
      // multi-select's own label is its name for a screen reader).
      ExpressiveFormField(
        labelText: 'Topics',
        helperText: 'Type to filter; Backspace steps onto the chips.',
        child: ExpressiveMultiSelect<String>(
          labelText: 'Topics',
          hintText: 'Add a topic',
          options: _topics,
          values: _chosen,
          onChanged: (v) => setState(() => _chosen = v),
        ),
      ),
    ],
  );
}

/// Two topics chosen in the field.
Widget kitSpecimenMultiSelectTags() => ExpressiveMultiSelect<String>(
  labelText: 'Topics',
  hintText: 'Add a topic',
  options: _topics,
  values: const <String>['design', 'writing'],
  onChanged: (_) {},
);

class _MenuBars extends StatelessWidget {
  const _MenuBars();

  @override
  Widget build(BuildContext context) => kitSection(
    'Menu bar · menus that open one from the next',
    children: <Widget>[kitSpecimenMenuBar()],
  );
}

/// File, Edit and View, closed.
Widget kitSpecimenMenuBar() => Builder(
  builder: (context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: ExpressiveMenuBar(
      menus: <ExpressiveMenuBarEntry>[
        ExpressiveMenuBarEntry(
          'File',
          children: <ExpressiveMenuBarEntry>[
            ExpressiveMenuBarEntry(
              'New',
              shortcut: _shortcut(context, LogicalKeyboardKey.keyN),
              onPressed: () {},
            ),
            ExpressiveMenuBarEntry(
              'Open…',
              shortcut: _shortcut(context, LogicalKeyboardKey.keyO),
              onPressed: () {},
            ),
            const ExpressiveMenuBarEntry.divider(),
            ExpressiveMenuBarEntry('Close', onPressed: () {}),
          ],
        ),
        ExpressiveMenuBarEntry(
          'Edit',
          children: <ExpressiveMenuBarEntry>[
            ExpressiveMenuBarEntry(
              'Undo',
              shortcut: _shortcut(context, LogicalKeyboardKey.keyZ),
              onPressed: () {},
            ),
            ExpressiveMenuBarEntry('Redo', onPressed: () {}),
          ],
        ),
        ExpressiveMenuBarEntry(
          'View',
          children: <ExpressiveMenuBarEntry>[
            ExpressiveMenuBarEntry(
              'Show ruler',
              checked: true,
              onPressed: () {},
            ),
            ExpressiveMenuBarEntry(
              'Show grid',
              checked: false,
              onPressed: () {},
            ),
          ],
        ),
      ],
    ),
  ),
);

/// [key] with the platform's command modifier (⌘ on macOS and iOS, Ctrl
/// elsewhere), labelled as the platform's menus label it.
String _shortcut(BuildContext context, LogicalKeyboardKey key) {
  final apple =
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.iOS;
  return rawShortcutLabel(
    context,
    SingleActivator(key, meta: apple, control: !apple),
  );
}
