// Asking for something, and keeping it set: fields in a labelled group, choices with notes, checkboxes for on and off, and the
// one action at the window's foot. Its stars are RetroDesktopGroupBox and RetroDesktopChoices in the active window. Copy it for sign-up,
// a booking, an order, settings, a profile. This form uses RetroDesktopCheckRow for its on/off settings.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:retro_desktop_ui/src/retro_desktop/parts/layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key, this.onSave});
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    return RetroDesktopScaffold(
      appBar: const RetroDesktopAppBar(title: Text('Your details')),
      body: RetroDesktopDesktop(
        active: 'Your details',
        tiles: [
          RetroDesktopWindowColumn(
            span: 7,
            windows: [
              RetroDesktopWindow(
                title: const Text('Your details'),
                icon: const Icon(LucideIcons.user),
                status: const [Text('Saved 09:14')],
                child: RetroDesktopSections(
                  children: [
                    RetroDesktopBeside(
                      object: const RetroDesktopMonogram('YN'),
                      child: const RetroDesktopSectionHeader(
                        Text('Your name'),
                        subtitle: Text('Member since 2019'),
                      ),
                    ),
                    RetroDesktopGroupBox(
                      title: const Text('Name and address'),
                      icon: const Icon(LucideIcons.mail),
                      child: RetroDesktopColumn(
                        gap: 12,
                        children: [
                          const RetroDesktopFormField(
                            labelText: 'Name',
                            child: RetroDesktopTextField(
                              initialValue: 'Your name',
                            ),
                          ),
                          const RetroDesktopFormField(
                            labelText: 'Email',
                            helperText: 'Only for your receipts',
                            child: RetroDesktopTextField(
                              hintText: 'you@example.com',
                              leading: Icon(LucideIcons.mail),
                            ),
                          ),
                          RetroDesktopFormField(
                            labelText: 'Region',
                            child: RetroDesktopPopupButton(
                              const Text('Pick one'),
                              onPressed: onSave,
                            ),
                          ),
                        ],
                      ),
                    ),
                    RetroDesktopGroupBox(
                      title: const Text('How often'),
                      child: RetroDesktopChoices(
                        options: const [
                          RetroDesktopChoice('Every day', subtitle: 'At nine'),
                          RetroDesktopChoice(
                            'Every week',
                            subtitle: 'On Monday',
                          ),
                          RetroDesktopChoice(
                            'Never',
                            subtitle: 'Only when asked',
                          ),
                        ],
                        onChanged: (_) {},
                        value: 'Every week',
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: RetroDesktopButton(
                        const Text('Save changes'),
                        isDefaultAction: true,
                        onPressed: onSave,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          RetroDesktopWindowColumn(
            span: 5,
            windows: [
              RetroDesktopWindow(
                title: const Text('Reminders'),
                icon: const Icon(LucideIcons.bell),
                child: RetroDesktopColumn(
                  gap: 8,
                  children: [
                    RetroDesktopCheckRow(
                      label: const Text('Before something is due'),
                      subtitle: 'An hour ahead',
                      value: true,
                      onChanged: (_) {},
                    ),
                    RetroDesktopCheckRow(
                      label: const Text('When someone replies'),
                      value: false,
                      onChanged: (_) {},
                    ),
                    const RetroDesktopDivider.etched(),
                    const RetroDesktopNumberField(
                      value: 2,
                      unit: 'reminders a day',
                      helperText: 'Up to 5',
                    ),
                  ],
                ),
              ),
              const RetroDesktopWindow(
                title: Text('About you'),
                child: RetroDesktopSections(
                  children: [
                    RetroDesktopDescriptionList([
                      RetroDesktopFact('Plan', 'The middle one'),
                      RetroDesktopFact('Renews', '14 Mar 2027', figures: true),
                      RetroDesktopFact('Devices', '3 of 5'),
                    ]),
                    RetroDesktopDivider.etched(),
                    RetroDesktopGaugeBlock(
                      value: '3',
                      of: 'of 5 devices',
                      share: .6,
                      endLabel: Text('60%'),
                      footStart: Text('In use'),
                      footEnd: Text('2 free'),
                    ),
                    RetroDesktopDivider.etched(),
                    RetroDesktopTreeBars(
                      rows: [
                        RetroDesktopTreeRow('Laptop', 'today', share: .9),
                        RetroDesktopTreeRow('Phone', 'today', share: .6),
                        RetroDesktopTreeRow('Tablet', 'Monday', share: .2),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
