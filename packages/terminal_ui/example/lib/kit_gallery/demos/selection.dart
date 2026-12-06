/// Choosing: [TermCheckbox] `[x]`, [TermRadio] `(•)` and [TermSwitch]
/// `[ ■]`, each live.
library;

import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import '../kit.dart';

Widget kitSelectionDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'selection',
  sections: [
    kitSection('live', children: [const _Live()]),
  ],
);

class _Live extends StatefulWidget {
  const _Live();

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  bool _failure = true;
  bool _success = false;
  bool? _all;
  String _strategy = 'rolling';
  bool _migrate = true;
  bool _follow = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const TermSectionHeader(title: Text('checkboxes')),
      TermCheckbox(
        value: _failure,
        label: Text('on failure'),
        onChanged: (v) => setState(() => _failure = v!),
      ),
      TermCheckbox(
        value: _success,
        label: Text('on success'),
        onChanged: (v) => setState(() => _success = v!),
      ),
      TermCheckbox(
        value: _all,
        tristate: true,
        label: Text('every event (some)'),
        onChanged: (v) => setState(() => _all = v),
      ),
      const TermCheckbox(
        value: true,
        label: Text('locked by the admin'),
        onChanged: null,
      ),
      const TermCheckbox(
        value: false,
        label: Text('accept the terms'),
        isError: true,
        onChanged: null,
      ),
      const TermSectionHeader(title: Text('radios')),
      // One choice, one Tab stop: the arrows move and choose, past the one
      // turned off.
      RadioGroup<String>(
        groupValue: _strategy,
        onChanged: (v) => setState(() => _strategy = v!),
        child: RawRadioGroupTraversal<String>(
          child: Semantics(
            label: 'strategy',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                TermRadio<String>(value: 'rolling', label: Text('rolling')),
                TermRadio<String>(
                  value: 'blue-green',
                  label: Text('blue-green'),
                ),
                TermRadio<String>(value: 'canary', label: Text('canary')),
                TermRadio<String>(
                  value: 'recreate',
                  label: Text('recreate (not here)'),
                  enabled: false,
                ),
              ],
            ),
          ),
        ),
      ),
      const TermSectionHeader(title: Text('switches')),
      TermSwitch(
        value: _migrate,
        label: Text('run migrations first'),
        onChanged: (v) => setState(() => _migrate = v),
      ),
      TermSwitch(
        value: _follow,
        label: Text('follow the log'),
        onChanged: (v) => setState(() => _follow = v),
      ),
      const TermSwitch(
        value: true,
        label: Text('audit log (always on)'),
        onChanged: null,
      ),
    ],
  );
}
