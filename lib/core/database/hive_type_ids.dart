/// Central registry of Hive type identifiers.
///
/// Every persisted model annotated with `@HiveType` needs a unique `typeId`
/// in the range `0`-`223`. Keeping them in one place makes clashes obvious as
/// new models are added.
///
/// Each constant here must match the `typeId` written on the corresponding
/// `@HiveType` annotation.
class HiveTypeIds {
  HiveTypeIds._();

  /// Reference model used only to validate that Hive code generation is wired
  /// up correctly. See `hive_models/hive_sample_item.dart`.
  static const int sampleItem = 0;

  /// Persisted cart line item (per-user cart box).
  static const int cartItem = 1;

  // Reserved for future features. Do not reuse these IDs.
  static const int deliveryAddress = 2;
  static const int userPreferences = 3;

  /// Persisted order line item nested inside an order record.
  static const int orderItem = 4;

  /// Persisted order snapshot (per-user orders box).
  static const int orderRecord = 5;
}
