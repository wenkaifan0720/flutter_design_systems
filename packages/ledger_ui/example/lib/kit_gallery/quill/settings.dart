/// Settings: the owner's profile, the alerts, the reading direction, the
/// preferences and the appearance, each a ruled section; Sign out at the
/// foot. The direction, the appearance and the density re-set the whole
/// app. The profile is the app's, so a changed name stays as Quill moves
/// between pages; signed out, the profile and the alerts give way to Sign
/// in and this device's settings remain.
library;

import 'package:ui_core/ui_core.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';
import 'quill.dart';
import 'words.dart';

class QuillSettings extends StatefulWidget {
  const QuillSettings({this.askSignOut = false, super.key});

  /// Whether it opens asking to sign out, the question over it.
  final bool askSignOut;

  @override
  State<QuillSettings> createState() => _QuillSettingsState();
}

class _QuillSettingsState extends State<QuillSettings> {
  @override
  void initState() {
    super.initState();
    if (widget.askSignOut) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _signOut();
      });
    }
  }

  Future<void> _edit(
    String label,
    String value,
    ValueChanged<String> done,
  ) async {
    final words = TextEditingController(text: value);
    final ok = await LedgerDialog.show(
      context,
      title: context.say('Change ${label.toLowerCase()}'),
      confirmLabel: context.say('Save'),
      children: [
        LedgerTextField(labelText: context.say(label), controller: words),
      ],
    );
    if (ok == true && words.text.trim().isNotEmpty) done(words.text.trim());
    words.dispose();
  }

  Future<void> _signOut() async {
    final ok = await LedgerDialog.show(
      context,
      title: context.say('Sign out of Quill?'),
      body: context.say(
        'Your entries stay on this device until you sign in again.',
      ),
      type: LedgerDialogType.destructive,
      confirmLabel: context.say('Sign out'),
    );
    if (ok == true && mounted) {
      context.findAncestorStateOfType<QuillFrameState>()?.signOut();
      LedgerToast.show(context, context.say('Signed out'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = QuillPrefs.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final wide = LedgerLayout.isWide(context);
    final paired = width >= LedgerAppShell.railFrom;
    final name = quillOwnerName(context);

    final profile = LedgerSection(
      head: LedgerHead(
        Text(context.say('Profile')),
        note: prefs.signedIn ? Text(context.say('Since Mar 2023')) : null,
      ),
      child: !prefs.signedIn
          ? const QuillSignedOut()
          : LedgerRows(
              children: [
                LedgerSettingRow(
                  title: Text(context.say('Name')),
                  value: Text(name),
                  onTap: () => _edit(
                    'Name',
                    name,
                    (v) => prefs.update((p) => p.name = v),
                  ),
                ),
                LedgerSettingRow(
                  title: Text(context.say('Email')),
                  value: Text(prefs.email),
                  onTap: () => _edit(
                    'Email',
                    prefs.email,
                    (v) => prefs.update((p) => p.email = v),
                  ),
                ),
                LedgerSettingRow(
                  title: Text(context.say('Phone')),
                  value: Text(prefs.phone),
                  onTap: () => _edit(
                    'Phone',
                    prefs.phone,
                    (v) => prefs.update((p) => p.phone = v),
                  ),
                ),
              ],
            ),
    );

    final alerts = LedgerSection(
      head: LedgerHead(
        Text(context.say('Alerts')),
        note: Text(context.say('What Quill tells you')),
      ),
      child: LedgerRows(
        children: [
          for (final a in kitAlerts)
            LedgerToggleRow(
              icon: Icon(a.icon),
              title: Text(context.say(a.label)),
              subtitle: Text(context.say(a.sub)),
              value: prefs.alerts[a.label] ?? false,
              onChanged: (v) => prefs.update((p) => p.alerts[a.label] = v),
            ),
        ],
      ),
    );

    // Quill's accounts and entries are kept in dollars, so the currency is
    // a fact here, not a choice the app could not keep.
    final currency = LedgerRows(
      children: [
        LedgerSettingRow(
          title: Text(context.say('Currency')),
          value: Text(context.say('US dollar')),
          subtitle: Text(context.say('Accounts are kept in dollars')),
        ),
      ],
    );
    final week = LedgerSelect<String>(
      labelText: context.say('Week starts on'),
      value: prefs.weekStart,
      helperText: context.say('The first day of each week'),
      items: [
        LedgerSelectItem(value: 'monday', label: context.say('Monday')),
        LedgerSelectItem(value: 'sunday', label: context.say('Sunday')),
      ],
      onChanged: (v) => prefs.update((p) => p.weekStart = v),
    );
    final density = LedgerSelect<LedgerDensity>(
      labelText: context.say('Density'),
      value: prefs.density,
      helperText: context.say('Compact fits more entries on a screen'),
      items: [
        LedgerSelectItem(
          value: LedgerDensity.standard,
          label: context.say('Standard'),
        ),
        LedgerSelectItem(
          value: LedgerDensity.comfortable,
          label: context.say('Comfortable'),
        ),
        LedgerSelectItem(
          value: LedgerDensity.compact,
          label: context.say('Compact'),
        ),
      ],
      onChanged: (v) => prefs.update((p) => p.density = v),
    );
    const fieldGap = SizedBox.square(dimension: LedgerSpacing.s24);
    final preferences = LedgerSection(
      head: LedgerHead(
        Text(context.say('Preferences')),
        note: Text(context.say('This device')),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          currency,
          fieldGap,
          // Two blanks on the half grid from 600, each the width of its
          // words, not the column's; each says what it changes on one line
          // under it, so the two stand at one height.
          if (paired)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: week),
                const SizedBox(width: LedgerSpacing.s24),
                Expanded(child: density),
              ],
            )
          else ...[
            week,
            fieldGap,
            density,
          ],
        ],
      ),
    );

    final appearance = LedgerSection(
      head: LedgerHead(
        Text(context.say('Appearance')),
        note: Text(context.say('Paper and ink')),
      ),
      // One choice, one Tab stop: the arrows move and choose.
      child: RadioGroup<QuillAppearance>(
        groupValue: prefs.appearance,
        onChanged: (v) {
          if (v != null) prefs.update((p) => p.appearance = v);
        },
        child: RawRadioGroupTraversal<QuillAppearance>(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final value in QuillAppearance.values)
                LedgerRadio<QuillAppearance>(
                  value: value,
                  label: Text(switch (value) {
                    QuillAppearance.light => context.say('Light'),
                    QuillAppearance.dark => context.say('Dark'),
                    QuillAppearance.system => context.say('As the system is'),
                  }),
                ),
            ],
          ),
        ),
      ),
    );

    final reading = LedgerSection(
      head: LedgerHead(
        Text(context.say('Reading')),
        note: Text(context.say('Which way the pages run')),
      ),
      child: LedgerToggleRow(
        icon: const Icon(LucideIcons.arrowRightLeft),
        title: Text(context.say('Right to left')),
        subtitle: Text(
          context.say('The pages mirrored, as Arabic and Hebrew read'),
        ),
        value: prefs.direction == TextDirection.rtl,
        onChanged: (on) => prefs.update(
          (p) => p.direction = on ? TextDirection.rtl : TextDirection.ltr,
        ),
      ),
    );

    // On a phone it spans the column, as a phone's last act does; from 600
    // it hugs its words on the section's keyline (a 512 bar read as a
    // banner).
    final signOut = Align(
      alignment: AlignmentDirectional.centerStart,
      child: LedgerButton(
        Text(context.say('Sign out')),
        isDestructiveAction: true,
        expand: !paired,
        onPressed: _signOut,
      ),
    );

    const gap = SizedBox.square(dimension: LedgerSpacing.s40);
    return LedgerScreen(
      topBar: LedgerTopBar(
        title: Text(context.say('Settings')),
        meta: Text(context.say('Quill 1.0')),
      ),
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      profile,
                      if (prefs.signedIn) ...[gap, alerts],
                      gap,
                      reading,
                    ],
                  ),
                ),
                const SizedBox(width: LedgerSpacing.s56),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      preferences,
                      gap,
                      appearance,
                      if (prefs.signedIn) ...[gap, signOut],
                    ],
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                profile,
                if (prefs.signedIn) ...[gap, alerts],
                gap,
                reading,
                gap,
                preferences,
                gap,
                appearance,
                if (prefs.signedIn) ...[gap, signOut],
              ],
            ),
    );
  }
}
