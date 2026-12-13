import 'package:flutter/widgets.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

void main() => runApp(const Gallery());

class Gallery extends StatefulWidget {
  const Gallery({super.key});

  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  Brightness _brightness = Brightness.dark;

  @override
  Widget build(BuildContext context) => PolariscopeApp(
    title: 'Polariscope',
    brightness: _brightness,
    debugShowCheckedModeBanner: false,
    home: Builder(
      builder: (context) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              PolariscopeButton.primary(
                onPressed: () {},
                child: const Text('Save'),
              ),
              PolariscopeButton(onPressed: () {}, child: const Text('Cancel')),
              PolariscopeButton.text(
                onPressed: () {},
                child: const Text('Skip'),
              ),
              const PolariscopeButton(onPressed: null, child: Text('Disabled')),
              PolariscopeButton.primary(
                onPressed: () {},
                isDestructiveAction: true,
                child: const Text('Delete'),
              ),
              PolariscopeIconButton(
                icon: const PolariscopeIcon(PolariscopeIcons.moon),
                semanticLabel: 'Night',
                onPressed: () => setState(
                  () => _brightness = _brightness == Brightness.dark
                      ? Brightness.light
                      : Brightness.dark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          PolariscopeCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Today'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    PolariscopeButton(
                      onPressed: () {},
                      icon: const PolariscopeIcon(PolariscopeIcons.play),
                      child: const Text('Start'),
                    ),
                    const SizedBox(width: 12),
                    PolariscopeButton.primary(
                      onPressed: () {},
                      child: const Text('Log time'),
                    ),
                  ],
                ),
                const SizedBox(height: 60),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
