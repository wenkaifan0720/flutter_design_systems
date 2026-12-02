// Full 89-row component inventory gallery: 88 live Cyberdeck specimens plus
// the explicit reason FloatingActionButton is deliberately absent.
import 'package:cyberdeck_ui/cyberdeck_parts.dart'
    show CyberdeckInventoryGallery, cyberdeckInventory;
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import '../kit.dart';

/// The full inventory gallery page.
Widget kitInventoryDemo(Brightness brightness) => Builder(
  builder: (context) {
    final page = CyberdeckScreen(
      topBar: CyberdeckAppBar(
        title: Text('Component inventory'),
        onBack: ModalRoute.of(context)?.canPop ?? false
            ? () => Navigator.of(context).maybePop()
            : null,
        readouts: [
          CyberdeckReadout(
            label: Text('Present'),
            value: Text('${cyberdeckInventory.presentCount}/89'),
          ),
          CyberdeckReadout(
            label: Text('Absent'),
            value: Text('${cyberdeckInventory.absentCount}'.padLeft(2, '0')),
          ),
        ],
      ),
      body: const SizedBox(height: 760, child: CyberdeckInventoryGallery()),
    );
    if (KitGalleryScope.of(context)) return page;
    return kitApp(brightness: brightness, home: page);
  },
);
