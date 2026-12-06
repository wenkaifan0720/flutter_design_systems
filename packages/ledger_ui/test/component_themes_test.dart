// Every part theme travels with LedgerComponentThemes: copyWith sets it alone,
// merge lays one over another slot by slot, lerp lands on its ends, and equal
// values are equal. The list is the class's own, so a theme added without its
// copyWith, merge, lerp or equality fails here.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  const a = LedgerStyle(padding: WidgetStatePropertyAll(EdgeInsets.all(4)));
  const b = LedgerStyle(
    backgroundColor: WidgetStatePropertyAll(Color(0xFF123456)),
    padding: WidgetStatePropertyAll(EdgeInsets.all(8)),
  );
  final themes =
      <
        String,
        (
          LedgerComponentThemes Function(LedgerComponentThemes, LedgerStyle),
          LedgerStyle? Function(LedgerComponentThemes),
        )
      >{
        'button': ((c, s) => c.copyWith(button: s), (c) => c.button),
        'filledButton': (
          (c, s) => c.copyWith(filledButton: s),
          (c) => c.filledButton,
        ),
        'inkButton': ((c, s) => c.copyWith(inkButton: s), (c) => c.inkButton),
        'textButton': (
          (c, s) => c.copyWith(textButton: s),
          (c) => c.textButton,
        ),
        'iconButton': (
          (c, s) => c.copyWith(iconButton: s),
          (c) => c.iconButton,
        ),
        'textField': ((c, s) => c.copyWith(textField: s), (c) => c.textField),
        'chip': ((c, s) => c.copyWith(chip: s), (c) => c.chip),
        'checkbox': ((c, s) => c.copyWith(checkbox: s), (c) => c.checkbox),
        'switchTheme': (
          (c, s) => c.copyWith(switchTheme: s),
          (c) => c.switchTheme,
        ),
        'segmentedControl': (
          (c, s) => c.copyWith(segmentedControl: s),
          (c) => c.segmentedControl,
        ),
        'toggleGroup': (
          (c, s) => c.copyWith(toggleGroup: s),
          (c) => c.toggleGroup,
        ),
        'badge': ((c, s) => c.copyWith(badge: s), (c) => c.badge),
        'banner': ((c, s) => c.copyWith(banner: s), (c) => c.banner),
        'tooltip': ((c, s) => c.copyWith(tooltip: s), (c) => c.tooltip),
        'toast': ((c, s) => c.copyWith(toast: s), (c) => c.toast),
        'dialog': ((c, s) => c.copyWith(dialog: s), (c) => c.dialog),
        'slip': ((c, s) => c.copyWith(slip: s), (c) => c.slip),
        'radio': ((c, s) => c.copyWith(radio: s), (c) => c.radio),
        'select': ((c, s) => c.copyWith(select: s), (c) => c.select),
        'menu': ((c, s) => c.copyWith(menu: s), (c) => c.menu),
        'tabs': ((c, s) => c.copyWith(tabs: s), (c) => c.tabs),
        'sheet': ((c, s) => c.copyWith(sheet: s), (c) => c.sheet),
        'sideSheet': ((c, s) => c.copyWith(sideSheet: s), (c) => c.sideSheet),
        'popover': ((c, s) => c.copyWith(popover: s), (c) => c.popover),
        'tag': ((c, s) => c.copyWith(tag: s), (c) => c.tag),
        'pill': ((c, s) => c.copyWith(pill: s), (c) => c.pill),
        'seal': ((c, s) => c.copyWith(seal: s), (c) => c.seal),
        'receipt': ((c, s) => c.copyWith(receipt: s), (c) => c.receipt),
        'stub': ((c, s) => c.copyWith(stub: s), (c) => c.stub),
        'figure': ((c, s) => c.copyWith(figure: s), (c) => c.figure),
        'leader': ((c, s) => c.copyWith(leader: s), (c) => c.leader),
        'avatar': ((c, s) => c.copyWith(avatar: s), (c) => c.avatar),
        'slider': ((c, s) => c.copyWith(slider: s), (c) => c.slider),
        'progress': ((c, s) => c.copyWith(progress: s), (c) => c.progress),
        'dataTable': ((c, s) => c.copyWith(dataTable: s), (c) => c.dataTable),
        'calendar': ((c, s) => c.copyWith(calendar: s), (c) => c.calendar),
        'topBar': ((c, s) => c.copyWith(topBar: s), (c) => c.topBar),
        'navBar': ((c, s) => c.copyWith(navBar: s), (c) => c.navBar),
        'disclosure': (
          (c, s) => c.copyWith(disclosure: s),
          (c) => c.disclosure,
        ),
        'timeline': ((c, s) => c.copyWith(timeline: s), (c) => c.timeline),
        'chart': ((c, s) => c.copyWith(chart: s), (c) => c.chart),
        'emptyState': (
          (c, s) => c.copyWith(emptyState: s),
          (c) => c.emptyState,
        ),
        'card': ((c, s) => c.copyWith(card: s), (c) => c.card),
        'head': ((c, s) => c.copyWith(head: s), (c) => c.head),
        'row': ((c, s) => c.copyWith(row: s), (c) => c.row),
        'quickActions': (
          (c, s) => c.copyWith(quickActions: s),
          (c) => c.quickActions,
        ),
        'notice': ((c, s) => c.copyWith(notice: s), (c) => c.notice),
        'pagination': (
          (c, s) => c.copyWith(pagination: s),
          (c) => c.pagination,
        ),
        'kbd': ((c, s) => c.copyWith(kbd: s), (c) => c.kbd),
        'stepper': ((c, s) => c.copyWith(stepper: s), (c) => c.stepper),
        'divider': ((c, s) => c.copyWith(divider: s), (c) => c.divider),
        'media': ((c, s) => c.copyWith(media: s), (c) => c.media),
        'swipeActions': (
          (c, s) => c.copyWith(swipeActions: s),
          (c) => c.swipeActions,
        ),
        'scrollbar': ((c, s) => c.copyWith(scrollbar: s), (c) => c.scrollbar),
        'actionBar': ((c, s) => c.copyWith(actionBar: s), (c) => c.actionBar),
        'carousel': ((c, s) => c.copyWith(carousel: s), (c) => c.carousel),
        'fileUpload': (
          (c, s) => c.copyWith(fileUpload: s),
          (c) => c.fileUpload,
        ),
      };

  test('the list holds every part theme the inspector names', () {
    final named = const LedgerComponentThemes(
      button: a,
      filledButton: a,
      inkButton: a,
      textButton: a,
      iconButton: a,
      textField: a,
      chip: a,
      checkbox: a,
      switchTheme: a,
      segmentedControl: a,
      toggleGroup: a,
      badge: a,
      banner: a,
      tooltip: a,
      toast: a,
      dialog: a,
      slip: a,
      radio: a,
      select: a,
      menu: a,
      tabs: a,
      sheet: a,
      sideSheet: a,
      popover: a,
      tag: a,
      pill: a,
      seal: a,
      receipt: a,
      stub: a,
      figure: a,
      leader: a,
      avatar: a,
      slider: a,
      progress: a,
      dataTable: a,
      calendar: a,
      topBar: a,
      navBar: a,
      disclosure: a,
      timeline: a,
      chart: a,
      emptyState: a,
      card: a,
      head: a,
      row: a,
      quickActions: a,
      notice: a,
      pagination: a,
      kbd: a,
      stepper: a,
      divider: a,
      media: a,
      swipeActions: a,
      scrollbar: a,
      actionBar: a,
      carousel: a,
      fileUpload: a,
    ).toDiagnosticsNode().getProperties().map((p) => p.name).toSet();
    expect(named, themes.keys.toSet());
  });

  for (final MapEntry(key: name, value: (set, get)) in themes.entries) {
    group(name, () {
      test('copyWith sets it and nothing else', () {
        final one = set(const LedgerComponentThemes(), a);
        expect(get(one), a);
        expect(one.isEmpty, isFalse);
        for (final MapEntry(key: other, value: (_, read)) in themes.entries) {
          if (other != name) expect(read(one), isNull, reason: other);
        }
        expect(set(one, b), isNot(one));
        expect(one.copyWith(), one);
      });

      test('merge: a slot the other sets wins, one it leaves keeps', () {
        final under = set(const LedgerComponentThemes(), a);
        final over = set(const LedgerComponentThemes(), b);
        expect(get(under.merge(const LedgerComponentThemes())), a);
        expect(get(const LedgerComponentThemes().merge(over)), b);
        final both = get(under.merge(over))!;
        expect(both.padding?.resolve(const {}), const EdgeInsets.all(8));
        expect(
          both.backgroundColor?.resolve(const {}),
          const Color(0xFF123456),
        );
      });

      test('lerp lands on its ends', () {
        final from = set(const LedgerComponentThemes(), a);
        final to = set(const LedgerComponentThemes(), b);
        expect(get(LedgerComponentThemes.lerp(from, to, 0)), a);
        expect(get(LedgerComponentThemes.lerp(from, to, 1)), b);
      });

      test('equal by value', () {
        final one = set(const LedgerComponentThemes(), a);
        final again = set(const LedgerComponentThemes(), a);
        expect(again, one);
        expect(again.hashCode, one.hashCode);
        expect(set(const LedgerComponentThemes(), b), isNot(one));
      });
    });
  }
}
