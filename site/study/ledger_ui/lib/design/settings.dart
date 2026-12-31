import 'package:ledger_ui/ledger_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookChoice, LookSettings, LookSwitch;

/// What the documentation lets a reader change in Ledger.
final siteSettings = LookSettings<LedgerThemeData>([
  LookChoice(
    id: 'paper',
    name: 'Paper',
    options: const {
      'plain': 'Plain',
      'laid': 'Laid',
      'feint': 'Feint',
      'quadrille': 'Squared',
    },
    // Its rules lie under the page's own, where few eyes find them.
    styleOnly: const {'feint'},
    read: (theme) => theme.marks.paper.grain.name,
    set: (theme, value) => theme.copyWith(
      marks: theme.marks.copyWith(
        paper: theme.marks.paper.copyWith(
          grain: LedgerPaperGrain.values.byName(value),
        ),
      ),
    ),
  ),
  LookSwitch(
    id: 'margin',
    name: 'Margin line',
    read: (theme) => theme.marks.rules.margin,
    set: (theme, on) => theme.copyWith(
      marks: theme.marks.copyWith(
        rules: theme.marks.rules.copyWith(margin: on),
      ),
    ),
  ),
  LookChoice(
    id: 'leaders',
    name: 'Leaders',
    where: 'Between a name and its sum',
    options: const {
      'dots': 'Dots',
      'dashes': 'Dashes',
      'rule': 'Line',
      'none': 'None',
    },
    // So short that beside dots they are no choice.
    styleOnly: const {'dashes'},
    read: (theme) => theme.marks.leader.style.name,
    set: (theme, value) => value == theme.marks.leader.style.name
        ? theme
        : theme.copyWith(marks: theme.marks.copyWith(leader: _leaders[value])),
  ),
]);

const _leaders = {
  'dots': LedgerLeader.dots,
  'rule': LedgerLeader.rule,
  'none': LedgerLeader.none,
};
