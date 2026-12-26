part of '../stint_liquid_glass_design.dart';

extension _Settings on _Desk {
  Widget settings() {
    final s = c.settings;
    Widget row(String label, Widget trailing, {Widget? subtitle}) => GlassListRow(title: Text(label), subtitle: subtitle, trailing: trailing);
    return page(
      scroll: scrolls[Place.settings]!,
      title: w.place(Place.settings),
      body: (room) => _Scroll(
        controller: scrolls[Place.settings],
        padding: room,
        children: [
          GlassListSection(
            header: Text(w.preferences),
            children: [
              row(
                w.appearance,
                GlassMenuPicker<Appearance>(
                  value: s.appearance,
                  options: Appearance.values,
                  labelOf: w.appearanceName,
                  semanticLabel: w.appearance,
                  onChanged: (v) => s.update(() => s.appearance = v),
                ),
              ),
              row(
                w.glass,
                ListenableBuilder(
                  listenable: glassStyle,
                  builder: (context, _) => GlassMenuPicker<String>(
                    value: glassStyle.value,
                    options: glassStyles.keys.toList(),
                    labelOf: w.glassStyleName,
                    semanticLabel: w.glass,
                    onChanged: (v) => glassStyle.value = v,
                  ),
                ),
              ),
              row(
                w.glassParts,
                ListenableBuilder(
                  listenable: glassParts,
                  builder: (context, _) => GlassMenuPicker<GlassParts>(
                    value: glassParts.value,
                    options: GlassParts.values,
                    labelOf: w.glassPartsName,
                    semanticLabel: w.glassParts,
                    onChanged: (v) => glassParts.value = v,
                  ),
                ),
              ),
              row(
                w.textSize,
                GlassMenuPicker<double>(
                  value: s.scale ?? 1,
                  options: const [1, 1.5, 2],
                  labelOf: w.percent,
                  semanticLabel: w.textSize,
                  onChanged: (v) => s.update(() => s.scale = v),
                ),
              ),
              row(
                w.languageLabel,
                GlassMenuPicker<StintLanguage>(
                  value: s.language,
                  options: StintLanguage.values,
                  labelOf: (l) => l.nativeName,
                  semanticLabel: w.languageLabel,
                  onChanged: (v) => s.update(() => s.language = v),
                ),
              ),
              // The setting's value under its name, as the rows above show theirs.
              row(
                w.density,
                subtitle: Text(s.compact ? w.compact : w.standard),
                GlassSwitch(value: s.compact, semanticLabel: w.density, onChanged: (v) => s.update(() => s.compact = v)),
              ),
            ],
          ),
          // The week's target is set a step at a time, as iOS sets a goal: − and +, the hours beside them.
          GlassListSection(
            header: Text(w.workWeek),
            children: [
              GlassListRow(
                title: Text(w.weekTarget),
                additionalInfo: Text(w.duration(s.weekTarget)),
                trailing: GlassStepper(
                  value: s.weekTarget / 60,
                  min: 5,
                  max: 60,
                  semanticLabel: w.weekTarget,
                  semanticFormatterCallback: (hours) => w.duration((hours * 60).round()),
                  onChanged: (hours) => s.update(() => s.weekTarget = (hours * 60).round()),
                ),
              ),
            ],
          ),
          GlassListSection(
            header: Text(w.account),
            children: [
              GlassListRow(
                leading: GlassAvatar(initials: w.mayaInitials, size: 40, color: _Ink.accent(context)),
                title: Text(w.text(team.first.name)),
                subtitle: Text(w.teamName),
              ),
              GlassListRow(title: Text(w.about), subtitle: Text(w.aboutDetail)),
            ],
          ),
          // Sign out in a group of its own, as Settings sets a destructive act apart from the account's facts.
          GlassListSection(
            children: [
              GlassListRow(
                title: Text(w.signOut),
                role: GlassRowRole.destructive,
                onTap: () async {
                  var yes = false;
                  await showGlassAlert(
                    context,
                    title: w.signOut,
                    message: w.signOutMessage,
                    actions: [
                      GlassAlertAction(label: w.cancel, cancel: true, onPressed: () {}),
                      GlassAlertAction(label: w.signOut, destructive: true, onPressed: () => yes = true),
                    ],
                  );
                  if (mounted && yes) c.signIn(false);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
