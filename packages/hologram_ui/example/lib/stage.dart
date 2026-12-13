import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart' show RawMenuEntry;

import 'stage_b.dart';

/// One part alone at fixed points, for the first-touch measurements
/// (`#/parts/<name>`): the first at page y 185, a second at y 487.
class PartStage extends StatefulWidget {
  /// The stage of [part].
  const PartStage({super.key, required this.part});

  /// The part's name.
  final String part;

  @override
  State<PartStage> createState() => _PartStageState();
}

class _PartStageState extends State<PartStage> {
  bool _a = false;
  bool _b = true;
  String _radio = 'one';
  double _slider = 0.3;
  String? _select = 'studio';
  int _tab = 0;

  Widget _at(double y, Widget child, {double height = 120}) => Positioned(
    left: 0,
    right: 0,
    top: y - height / 2,
    height: height,
    child: Center(child: child),
  );

  Widget _wide(double y, Widget child, {double height = 120}) => Positioned(
    left: 40,
    right: 40,
    top: y - height / 2,
    height: height,
    child: Center(child: child),
  );

  @override
  Widget build(BuildContext context) {
    final p = widget.part;
    final kids = <Widget>[
      Positioned(
        left: 20,
        top: 40,
        child: Text(p, style: HologramTheme.of(context).textTheme.heading),
      ),
    ];
    void pair(Widget a, Widget b) {
      kids
        ..add(_at(185, a))
        ..add(_at(487, b));
    }

    switch (p) {
      case 'button':
        pair(
          HologramButton.primary(onPressed: () {}, child: const Text('Save')),
          HologramButton(onPressed: () {}, child: const Text('Cancel')),
        );
      case 'icon-button':
        pair(
          HologramIconButton(
            icon: const Icon(LucideIcons.star),
            semanticLabel: 'Star',
            selected: _a,
            onPressed: () => setState(() => _a = !_a),
          ),
          HologramIconButton(
            icon: const Icon(LucideIcons.bell),
            semanticLabel: 'Alerts',
            selected: _b,
            onPressed: () => setState(() => _b = !_b),
          ),
        );
      case 'checkbox':
        pair(
          HologramCheckbox(
            value: _a,
            semanticLabel: 'One',
            onChanged: (v) => setState(() => _a = v!),
          ),
          HologramCheckbox(
            value: _b,
            semanticLabel: 'Two',
            onChanged: (v) => setState(() => _b = v!),
          ),
        );
      case 'radio':
        kids.add(
          Positioned(
            left: 40,
            top: 145,
            child: HologramRadioGroup<String>(
              options: const [
                HologramRadioOption(value: 'one', label: 'By day'),
                HologramRadioOption(value: 'two', label: 'By week'),
              ],
              groupValue: _radio,
              onChanged: (v) => setState(() => _radio = v),
            ),
          ),
        );
      case 'switch':
        pair(
          HologramSwitch(
            value: _a,
            semanticLabel: 'One',
            onChanged: (v) => setState(() => _a = v),
          ),
          HologramSwitch(
            value: _b,
            semanticLabel: 'Two',
            onChanged: (v) => setState(() => _b = v),
          ),
        );
      case 'slider':
        kids.add(
          _wide(
            185,
            HologramSlider(
              value: _slider,
              semanticLabel: 'Focus',
              onChanged: (v) => setState(() => _slider = v),
            ),
          ),
        );
      case 'select':
        kids.add(
          _wide(
            185,
            HologramSelect<String>(
              items: const [
                HologramSelectItem(value: 'studio', label: 'Studio'),
                HologramSelectItem(value: 'web', label: 'Website'),
                HologramSelectItem(value: 'app', label: 'Mobile app'),
              ],
              value: _select,
              onChanged: (v) => setState(() => _select = v),
            ),
          ),
        );
      case 'menu':
        kids.add(
          _at(
            185,
            HologramMenu(
              entries: [
                RawMenuEntry(label: 'Edit', onPressed: () {}),
                RawMenuEntry(label: 'Duplicate', onPressed: () {}),
                RawMenuEntry(
                  label: 'Delete',
                  isDestructiveAction: true,
                  onPressed: () {},
                ),
              ],
              builder: (context, anchor) => HologramButton(
                onPressed: anchor.toggle,
                child: const Text('Actions'),
              ),
            ),
          ),
        );
      case 'tabs':
        kids.add(
          _wide(
            185,
            HologramTabs(
              tabs: const [Text('Today'), Text('Week'), Text('Month')],
              selectedIndex: _tab,
              onChanged: (i) => setState(() => _tab = i),
            ),
          ),
        );
      case 'chip':
        pair(
          HologramChip(
            label: const Text('Studio'),
            selected: _a,
            onSelected: (v) => setState(() => _a = v),
          ),
          HologramChip(
            label: const Text('Website'),
            selected: _b,
            onSelected: (v) => setState(() => _b = v),
          ),
        );
      case 'card':
        Widget card(String s) => SizedBox(
          width: 220,
          height: 96,
          child: HologramCard(onPressed: () {}, child: Text(s)),
        );
        pair(card('This week'), card('Last week'));
      case 'list-row':
        Widget row(String s, bool on) => SizedBox(
          width: 360,
          child: HologramListRow(
            leading: const Icon(LucideIcons.clock),
            title: Text(s),
            subtitle: const Text('Studio'),
            selected: on,
            onTap: () => setState(() {
              _a = s == 'Design review';
              _b = !_a;
            }),
          ),
        );
        pair(row('Design review', _a), row('Client call', _b));
      case 'dialog':
        kids.add(
          _at(
            185,
            HologramButton(
              onPressed: () => showHologramDialog<void>(
                context: context,
                barrierDismissible: true,
                builder: (context) => HologramDialog(
                  title: const Text('Discard this entry?'),
                  content: const Text('1 h 20 m will be lost.'),
                  actions: [
                    HologramButton.text(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Keep'),
                    ),
                    HologramButton.primary(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Discard'),
                    ),
                  ],
                ),
              ),
              child: const Text('Open dialog'),
            ),
          ),
        );
      case 'toast':
        pair(
          HologramButton(
            onPressed: () => showHologramToast(context, const Text('Saved')),
            child: const Text('Show toast'),
          ),
          HologramButton(
            onPressed: () =>
                showHologramToast(context, const Text('Saved again')),
            child: const Text('Show another'),
          ),
        );
      case 'text-field':
        kids.add(
          _wide(185, const HologramTextField(hintText: 'What are you on?')),
        );
      case 'progress':
        kids
          ..add(_wide(185, const HologramProgress(value: 0.6)))
          ..add(_wide(487, const HologramProgress()));
      default:
        kids.addAll(rowBStage(p));
    }
    return Stack(children: kids);
  }
}
