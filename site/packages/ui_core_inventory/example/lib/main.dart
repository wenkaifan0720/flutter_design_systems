// A look's inventory and its gallery: the look answers each row of the
// component checklist with a live specimen or the reason it leaves the row out,
// verify() names the rows it has not answered, and RawInventoryGallery lists the
// answers group by group. This look answers four rows; the gallery shows the
// rest as missing, and the line at the top counts them.
import 'package:flutter/widgets.dart';
import 'package:ui_core_inventory/ui_core_inventory.dart';

void main() => runApp(const InventoryExampleApp());

const Color _ink = Color(0xFF1F2328);
const Color _accent = Color(0xFF0969DA);

/// The look's answers.
final RawInventory inventory = RawInventory(
  look: 'Example',
  entries: [
    RawInventoryEntry.present(
      RawInventoryRow.button.id,
      (context) => const _Button('Save'),
    ),
    RawInventoryEntry.present(
      RawInventoryRow.link.id,
      (context) => const Text(
        'Terms',
        style: TextStyle(color: _accent, decoration: TextDecoration.underline),
      ),
    ),
    RawInventoryEntry.present(
      RawInventoryRow.divider.id,
      (context) => const SizedBox(
        height: 1,
        child: ColoredBox(color: Color(0xFFD0D7DE)),
      ),
    ),
    RawInventoryEntry.absent(
      RawInventoryRow.floatingActionButton.id,
      'A floating action button is Material vocabulary',
    ),
  ],
);

/// A bare [WidgetsApp] showing the gallery.
class InventoryExampleApp extends StatelessWidget {
  /// The example app.
  const InventoryExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    final problems = inventory.problems;
    return WidgetsApp(
      color: _accent,
      title: 'ui_core_inventory example',
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
      home: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: DefaultTextStyle(
          style: const TextStyle(fontSize: 16, color: _ink),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Text(
                  '${inventory.presentCount} present, ${inventory.absentCount} '
                  'absent on purpose, ${problems.length} to answer',
                ),
              ),
              Expanded(
                child: RawInventoryGallery(
                  inventory: inventory,
                  groupBuilder: (context, group, present, total) => Padding(
                    padding: const EdgeInsets.only(top: 24, bottom: 8),
                    child: Text(
                      '$group  $present/$total',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Button extends StatelessWidget {
  const _Button(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: _accent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Text(label, style: const TextStyle(color: Color(0xFFFFFFFF))),
      ),
    ),
  );
}
