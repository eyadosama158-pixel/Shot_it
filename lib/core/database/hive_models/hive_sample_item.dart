import 'package:hive/hive.dart';

import '../hive_type_ids.dart';

part 'hive_sample_item.g.dart';

/// Minimal sample model used only to verify that Hive code generation
/// (`build_runner` + `hive_generator`) is configured correctly.
///
/// The app does not persist this model. Real feature models should follow the
/// same pattern:
///  1. Add a unique id in `HiveTypeIds`.
///  2. Annotate the class with `@HiveType(typeId: <id>)` using that value.
///  3. Annotate persisted fields with `@HiveField(0)`, `@HiveField(1)`, ...
///  4. Run `dart run build_runner build --delete-conflicting-outputs`.
///  5. Register the generated adapter in `HiveInitializer`.
@HiveType(typeId: 0)
class HiveSampleItem {
  const HiveSampleItem({required this.id, required this.label});

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String label;

  static const int typeId = HiveTypeIds.sampleItem;
}
