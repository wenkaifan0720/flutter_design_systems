import 'package:flutter/widgets.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'common.dart';

/// Badges, tags, banners, status, progress and loading (`#/feedback`).
class FeedbackSheet extends StatelessWidget {
  const FeedbackSheet({super.key});

  @override
  Widget build(BuildContext context) => SheetPage(
    groups: [
      SheetGroup(
        title: 'Badges and tags',
        children: [
          Wrap(
            spacing: 22,
            runSpacing: 14,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const PolariscopeBadge(
                label: '3',
                semanticLabel: '3 unread',
                child: PolariscopeIcon(PolariscopeIcons.bell),
              ),
              const PolariscopeBadge(
                child: PolariscopeIcon(PolariscopeIcons.send),
              ),
              const PolariscopeBadge(label: '12', tone: PolariscopeTone.info),
              const PolariscopeBadge(
                label: 'New',
                tone: PolariscopeTone.success,
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              const PolariscopeTag(label: 'Draft'),
              const PolariscopeTag(
                label: 'Due today',
                tone: PolariscopeTone.warning,
              ),
              const PolariscopeTag(
                label: 'Done',
                tone: PolariscopeTone.success,
              ),
              const PolariscopeTag(
                label: 'Blocked',
                tone: PolariscopeTone.danger,
              ),
              PolariscopeTag(label: 'Studio', onDeleted: () {}),
            ],
          ),
        ],
      ),
      SheetGroup(
        title: 'Banners',
        width: 380,
        children: [
          PolariscopeBanner(
            tone: PolariscopeTone.warning,
            title: const Text('Offline'),
            message: const Text('Changes save when you reconnect.'),
            onDismiss: () {},
          ),
          PolariscopeBanner(
            tone: PolariscopeTone.success,
            message: const Text('Your week is exported.'),
            actions: [
              PolariscopeButton(
                small: true,
                onPressed: () {},
                child: const Text('Open'),
              ),
            ],
          ),
          const PolariscopeBanner(
            tone: PolariscopeTone.danger,
            title: Text('Sync failed'),
            message: Text('Two sessions could not be saved.'),
          ),
        ],
      ),
      SheetGroup(
        title: 'Progress and loading',
        children: [
          const Row(
            children: [
              PolariscopeSpinner(),
              SizedBox(width: 18),
              PolariscopeSpinner(size: 44),
              SizedBox(width: 18),
              Expanded(child: PolariscopeProgressBar(value: 0.6)),
            ],
          ),
          const PolariscopeMeter(value: 0.42, semanticLabel: 'Storage'),
          const PolariscopeMeter(value: 0.72, high: 0.7, semanticLabel: 'Week'),
          const PolariscopeMeter(
            value: 0.94,
            high: 0.7,
            optimum: 0.2,
            semanticLabel: 'Load',
          ),
          const Row(
            children: [
              PolariscopeSkeleton.circle(),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PolariscopeSkeleton(width: 160),
                    SizedBox(height: 8),
                    PolariscopeSkeleton(),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      SheetGroup(
        title: 'Status',
        children: [
          PolariscopeCard(
            child: PolariscopeStatusView(
              icon: const PolariscopeIcon(PolariscopeIcons.list),
              title: const Text('No tasks yet'),
              message: const Text('Tasks you add show here.'),
              actions: [
                PolariscopeButton.primary(
                  icon: const PolariscopeIcon(PolariscopeIcons.plus),
                  onPressed: () {},
                  child: const Text('Add a task'),
                ),
              ],
            ),
          ),
          PolariscopeCard(
            child: PolariscopeStatusView(
              compact: true,
              tone: PolariscopeTone.danger,
              title: const Text('Could not load the week'),
              actions: [
                PolariscopeButton(
                  small: true,
                  onPressed: () {},
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );
}
