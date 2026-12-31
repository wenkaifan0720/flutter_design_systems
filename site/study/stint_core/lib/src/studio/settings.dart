import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../stint_core.dart';
import 'faces.dart';
import 'kit.dart';
import 'studio.dart';

/// What Maya sets for herself. What an agent may do stands on its own page, and
/// a line here leads there.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.told, this.back});

  /// What Maya is told of, by the line that says it.
  final Set<int> told;

  /// Goes back, where a phone has the page over the one it was opened from.
  final VoidCallback? back;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context), host = context.host;
    final crew = context.crew, c = crew.c, w = c.words, s = c.settings;
    final phone = context.isPhone;
    final display = kit.section(
      context,
      title: w.display,
      child: Lines([
        SettingLine(
          w.appearance,
          kit.pick<Appearance>(
            context,
            label: w.appearance,
            value: s.appearance,
            options: [
              for (final a in Appearance.values) (a, w.appearanceName(a)),
            ],
            onChanged: (a) => s.update(() => s.appearance = a),
          ),
        ),
        SettingLine(
          w.textSize,
          kit.pick<double>(
            context,
            label: w.textSize,
            value: s.scale ?? 0,
            options: [
              (0, w.system),
              for (final n in [1.0, 1.5, 2.0]) (n, w.percent(n)),
            ],
            onChanged: (n) => s.update(() => s.scale = n == 0 ? null : n),
          ),
        ),
        ...host.ownDisplay,
        SettingLine(
          w.languageLabel,
          kit.pick<StintLanguage>(
            context,
            label: w.languageLabel,
            value: s.language,
            options: [for (final l in StintLanguage.values) (l, l.nativeName)],
            onChanged: (l) => s.update(() => s.language = l),
          ),
        ),
      ]),
    );
    final notices = kit.section(
      context,
      title: w.tellMeWhen,
      child: Lines([
        for (final (i, what) in w.notices.indexed)
          kit.toggle(
            context,
            label: what,
            value: told.contains(i),
            onChanged: (on) => host.tell(i, on: on),
          ),
      ]),
    );
    final signOut = kit.button(context, w.signOut, host.signOut, small: true);
    final account = kit.section(
      context,
      title: w.account,
      child: kit.account(
        context,
        name: c.personName('maya'),
        facts: [c.roleOf('maya'), w.teamName],
        signOut: signOut,
        card: Padding(
          padding: EdgeInsets.only(top: kit.down(6)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: kit.down(12),
            children: [
              // The button goes under the words where it would break them.
              RawBesideOrUnder(
                spacing: kit.along(12),
                underSpacing: kit.down(12),
                end: largeText(context) ? null : signOut,
                // On one line with the agents' faces and names.
                child: Row(
                  spacing: kit.along(kit.markGap),
                  children: [
                    kit.quietFace(context, 'maya'),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          KitText(c.personName('maya'), style: text.name),
                          Facts([c.roleOf('maya'), w.teamName]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Enlarged, the two have no room beside each other.
              if (largeText(context)) signOut,
            ],
          ),
        ),
      ),
    );
    final target = kit.section(
      context,
      title: w.weekTarget,
      trailing: KitText(
        w.duration(s.weekTarget),
        style: text.name.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(top: kit.down(4)),
        child: kit.slider(
          context,
          label: w.weekTarget,
          value: s.weekTarget / 60,
          min: 5,
          max: 45,
          say: (hours) => w.duration(hours.round() * 60),
          onChanged: (hours) =>
              s.update(() => s.weekTarget = hours.round() * 60),
        ),
      ),
    );
    final helpers = kit.section(
      context,
      title: w.agentsMayDo,
      child: Lines([
        for (final agent in agents)
          kit.row(
            context,
            leading: kit.quietFace(context, agent.id),
            title: agent.name,
            facts: w.asksFirst([
              for (final (what, rule) in crew.rules[agent.id]!)
                if (rule == Rule.ask) w.text(what),
            ]),
            // Large text needs more lines to say it all.
            factLines: largeText(context) ? 8 : 3,
            onPressed: () => host.showAgent(agent.id),
          ),
      ]),
    );
    final about = kit.section(
      context,
      title: w.about,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: kit.down(14),
        children: [
          KitText(w.aboutDemo, style: text.quiet),
          kit.button(
            context,
            w.takeTour,
            host.takeTour,
            sign: kit.sign(StudioSign.tour),
            small: true,
          ),
        ],
      ),
    );
    final back = this.back ?? () => host.go(Place.today);
    // All that a drop-down in Display can show: they have one width.
    final choices = PickColumn(
      names: [
        for (final a in Appearance.values) w.appearanceName(a),
        for (final n in [1.0, 1.5, 2.0]) w.percent(n),
        for (final l in StintLanguage.values) l.nativeName,
        w.system,
        if (host.ownDisplay.isNotEmpty) ...[w.standard, w.compact],
      ],
      child: display,
    );
    // Not in a phone's bar: it opens from Today, and goes back there.
    final page = kit.page(
      context,
      title: w.settings,
      back: phone ? back : null,
      acts: [if (!phone) ?host.searchAct],
      body: TwoColumns(
        phone ? [account, choices, notices] : [choices, notices],
        phone ? [target, helpers, about] : [account, target, helpers, about],
      ),
    );
    if (!phone) return page;
    return this.back == null
        ? StintBack.place(onBack: back, child: page)
        : StintBack(onBack: back, child: page);
  }
}

/// A setting's name and the control that changes it.
class SettingLine extends StatelessWidget {
  const SettingLine(this.name, this.control, {super.key});

  final String name;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: kit.down(52)),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        // Large controls would touch from one line to the next.
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: largeText(context) ? kit.down(8) : 0,
          ),
          child: NameAndControl(name, control),
        ),
      ),
    );
  }
}

/// What is set, and what sets it at the row's end; under the name where large text
/// leaves its words no room beside it.
class NameAndControl extends StatelessWidget {
  const NameAndControl(this.name, this.control, {super.key});

  final String name;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit;
    return RawBesideOrUnder(
      spacing: kit.along(12),
      underSpacing: kit.down(8),
      end: control,
      child: KitText(name, style: kit.text(context).row),
    );
  }
}
