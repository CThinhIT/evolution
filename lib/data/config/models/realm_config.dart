import '../json_reader.dart';

/// Which floating island stands for a realm on the realm map, and how high
/// it floats: the green island of the seven eras in the middle, the golden
/// heavenly court high in the clouds, the black underworld low over the
/// abyss. Art: `assets/images/world/island_<theme>.png`.
enum RealmTheme { mortal, celestial, infernal }

/// A map (Hạ Giới, Thiên Giới, …). Each realm has its own ordered chain of eras.
class RealmConfig {
  const RealmConfig({
    required this.id,
    required this.name,
    required this.order,
    required this.playable,
    required this.eraIds,
    this.description = '',
    this.theme = RealmTheme.mortal,
  });

  factory RealmConfig.fromJson(JsonReader json) => RealmConfig(
    id: json.string('id'),
    name: json.string('name'),
    order: json.integer('order'),
    playable: json.boolean('playable'),
    eraIds: json.stringList('eraIds'),
    description: json.optionalString('description') ?? '',
    theme: json.has('theme') ? json.enumByName('theme', RealmTheme.values) : RealmTheme.mortal,
  );

  final String id;
  final String name;
  final int order;

  /// One or two sentences for the realm map (Vietnamese).
  final String description;
  final RealmTheme theme;

  /// False for realms that are announced but have no content yet.
  final bool playable;

  /// Era ids in evolution order.
  final List<String> eraIds;
}
