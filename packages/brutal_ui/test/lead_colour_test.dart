// The palette's lead block colour has a role's name, lead: it was lime, a
// name a palette broke (Zine's is peach). 1.0.0 drops the old name.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'palettes.dart';

const _peach = Color(0xFFFFC2A1);

BrutalColors _made({Color? lead}) {
  const c = BrutalColors.light();
  return BrutalColors(
    brightness: c.brightness,
    paper: c.paper,
    surface: c.surface,
    foreground: c.foreground,
    textMuted: c.textMuted,
    disabled: c.disabled,
    signal: c.signal,
    onSignal: c.onSignal,
    danger: c.danger,
    onDanger: c.onDanger,
    lead: lead,
    blue: c.blue,
    pink: c.pink,
    violet: c.violet,
    onBlock: c.onBlock,
    scrim: c.scrim,
  );
}

void main() {
  test("each palette's lead is its own block colour", () {
    final colors = zine.theme(Brightness.light).colors;
    expect(colors.lead, _peach);
    expect(colors.onColor(colors.lead), colors.onBlock);
    expect(const BrutalColors.light().lead, const Color(0xFFB8F229));
  });

  test('a lead given is the lead', () {
    expect(_made(lead: _peach).lead, _peach);
    expect(const BrutalColors.light().copyWith(lead: _peach).lead, _peach);
    expect(
      BrutalThemeData.from(
        signal: const Color(0xFF2F5BFF),
        lead: _peach,
      ).colors.lead,
      _peach,
    );
  });

  test("given none, the lead is the look's own lime", () {
    expect(_made().lead, const Color(0xFFB8F229));
  });

  test('the colours describe the lead by its name', () {
    final words = const BrutalColors.light().toDiagnosticsNode().toStringDeep();
    expect(words, contains('lead:'));
    expect(words, isNot(contains('lime:')));
  });
}
