import 'package:flutter/services.dart';
import 'package:appliance_ui/appliance_ui.dart';

import '../kit.dart';

/// Keys: the ordinary key, the signal key, the printed legend, square keys.
Widget kitButtonsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Buttons',
  sections: const [_Keys(), _MoreKeys()],
);

class _Keys extends StatefulWidget {
  const _Keys();

  @override
  State<_Keys> createState() => _KeysState();
}

class _KeysState extends State<_Keys> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KitSection(
        title: 'Keys',
        note: 'A press sinks the key; it springs back when let go.',
        children: [
          KitRow(
            children: [
              ApplianceButton.filled(
                onPressed: () {},
                child: const Text('Add to basket'),
              ),
              ApplianceButton(
                onPressed: () {},
                child: const Text('Save for later'),
              ),
              ApplianceButton.text(
                onPressed: () {},
                child: const Text('Details'),
              ),
            ],
          ),
          KitRow(
            children: [
              ApplianceButton(
                icon: const Icon(LucideIcons.search),
                onPressed: () {},
                child: const Text('Search'),
              ),
              ApplianceButton.filled(
                isDestructiveAction: true,
                onPressed: () {},
                child: const Text('Remove'),
              ),
              const ApplianceButton(onPressed: null, child: Text('Disabled')),
              const ApplianceButton.filled(
                onPressed: null,
                child: Text('Disabled'),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: ApplianceSpacing.extraLarge),
      KitSection(
        title: 'Square keys',
        note: 'A toggle key latches down and lights its lamp.',
        children: [
          KitRow(
            children: [
              ApplianceIconButton(
                icon: const Icon(LucideIcons.search),
                semanticLabel: 'Search',
                onPressed: () {},
              ),
              ApplianceIconButton(
                icon: const Icon(LucideIcons.heart),
                semanticLabel: 'Save',
                selected: _saved,
                onPressed: () => setState(() => _saved = !_saved),
              ),
              const ApplianceIconButton(
                icon: Icon(LucideIcons.trash2),
                semanticLabel: 'Remove',
                onPressed: null,
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// The other keys: a strip of keys, latching keys, a split key, links, key
/// caps.
class _MoreKeys extends StatefulWidget {
  const _MoreKeys();

  @override
  State<_MoreKeys> createState() => _MoreKeysState();
}

class _MoreKeysState extends State<_MoreKeys> {
  Set<String> _programme = {'eco'};
  Set<String> _marks = {'bold'};

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KitSection(
        title: 'Key strips',
        note: 'Keys moulded into one strip; latching keys stay down, lamp lit.',
        children: [
          ApplianceToolbar(
            semanticLabel: 'Text',
            children: [
              ApplianceIconButton(
                icon: const Icon(LucideIcons.bold),
                semanticLabel: 'Bold',
                onPressed: () {},
              ),
              ApplianceIconButton(
                icon: const Icon(LucideIcons.italic),
                semanticLabel: 'Italic',
                onPressed: () {},
              ),
              ApplianceIconButton(
                icon: const Icon(LucideIcons.link),
                semanticLabel: 'Link',
                onPressed: () {},
              ),
            ],
          ),
          ApplianceToggleGroup<String>(
            semanticLabel: 'Programme',
            options: const [
              ApplianceToggleOption(value: 'eco', label: Text('Eco')),
              ApplianceToggleOption(value: 'quick', label: Text('Quick')),
              ApplianceToggleOption(value: 'deep', label: Text('Deep')),
              ApplianceToggleOption(
                value: 'steam',
                label: Text('Steam'),
                enabled: false,
              ),
            ],
            selected: _programme,
            onSelectionChanged: (v) => setState(() => _programme = v),
          ),
          ApplianceToggleGroup<String>(
            semanticLabel: 'Marks',
            multiSelectionEnabled: true,
            emptySelectionAllowed: true,
            options: const [
              ApplianceToggleOption(
                value: 'bold',
                label: Text('Bold'),
                icon: Icon(LucideIcons.bold),
                showLabel: false,
              ),
              ApplianceToggleOption(
                value: 'italic',
                label: Text('Italic'),
                icon: Icon(LucideIcons.italic),
                showLabel: false,
              ),
              ApplianceToggleOption(
                value: 'underline',
                label: Text('Underline'),
                icon: Icon(LucideIcons.underline),
                showLabel: false,
              ),
            ],
            selected: _marks,
            onSelectionChanged: (v) => setState(() => _marks = v),
          ),
        ],
      ),
      const SizedBox(height: ApplianceSpacing.extraLarge),
      KitSection(
        title: 'Split keys, links and key caps',
        note: 'The split key\'s second half opens more ways to do it.',
        children: [
          KitRow(
            children: [
              ApplianceSplitButton(
                label: const Text('Save'),
                onPressed: () {},
                menuLabel: 'More ways to save',
                actions: [
                  RawSplitAction(label: 'Save a copy', onPressed: () {}),
                  RawSplitAction(label: 'Save as a template', onPressed: () {}),
                ],
              ),
              ApplianceSplitButton(
                label: const Text('Order'),
                filled: true,
                onPressed: () {},
                menuLabel: 'More ways to order',
                actions: [
                  RawSplitAction(label: 'Order every month', onPressed: () {}),
                ],
              ),
            ],
          ),
          KitRow(
            children: [
              ApplianceLink(
                const Text('Delivery and returns'),
                onPressed: () {},
              ),
              const ApplianceLink(Text('Gift cards (closed)'), onPressed: null),
            ],
          ),
          KitRow(
            children: [
              ApplianceKbd.shortcut(kitShortcut(LogicalKeyboardKey.keyK)),
              const ApplianceKbd(Text('Esc')),
            ],
          ),
        ],
      ),
    ],
  );
}
