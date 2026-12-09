import '../../../data/models/product_model.dart';

/// Maps the category names displayed in the UI to the fields that the
/// sneaker API actually provides.
///
/// The API does not expose a dedicated `category` field, so categories are
/// derived from the real `silhouette` and `name` values. A product can belong
/// to more than one category (for example a collaboration Air Jordan is both
/// a basketball shoe and a limited edition).
class ProductCategories {
  static const String all = 'All';
  static const String running = 'Running';
  static const String basketball = 'Basketball';
  static const String lifestyle = 'Lifestyle';
  static const String trainingGym = 'Training & Gym';
  static const String courtClassics = 'Court Classics';
  static const String limitedEditions = 'Limited Editions';

  static const List<String> options = [
    all,
    running,
    basketball,
    lifestyle,
    trainingGym,
    courtClassics,
    limitedEditions,
  ];

  static const List<String> _limitedEditionMarkers = [
    'travis scott',
    'a ma mani',
    'j. balvin',
    'marvel',
    'comme des gar',
    'undefeated',
    'april skateboards',
    'come tees',
    'paris saint-germain',
    'psg',
  ];

  static const List<String> _courtSilhouettes = [
    'air force',
    'dunk',
    'chuck',
    'new balance',
  ];

  static const List<String> _lifestyleSilhouettes = [
    ..._courtSilhouettes,
    'yeezy',
    'air jordan',
  ];

  static bool matches(ProductModel product, String category) {
    if (category == all || category.trim().isEmpty) return true;

    final silhouette = product.silhouette.toLowerCase();
    final name = product.name.toLowerCase();

    switch (category) {
      case running:
        return silhouette.contains('yeezy') || silhouette.contains('boost');
      case basketball:
        return silhouette.startsWith('air jordan');
      case lifestyle:
        return _matchesAny(silhouette, _lifestyleSilhouettes);
      case trainingGym:
        // The bundled catalogue does not contain dedicated training shoes.
        return false;
      case courtClassics:
        return _matchesAny(silhouette, _courtSilhouettes);
      case limitedEditions:
        return _matchesAny(name, _limitedEditionMarkers);
      default:
        return silhouette == category.toLowerCase() ||
            name.contains(category.toLowerCase());
    }
  }

  static bool _matchesAny(String value, List<String> markers) {
    for (final marker in markers) {
      if (value.contains(marker)) return true;
    }
    return false;
  }
}
