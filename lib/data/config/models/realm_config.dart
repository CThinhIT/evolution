import '../json_reader.dart';

/// A map (Hạ Giới, Thiên Giới, …). Each realm has its own ordered chain of eras.
class RealmConfig {
  const RealmConfig({
    required this.id,
    required this.name,
    required this.order,
    required this.playable,
    required this.eraIds,
  });

  factory RealmConfig.fromJson(JsonReader json) => RealmConfig(
    id: json.string('id'),
    name: json.string('name'),
    order: json.integer('order'),
    playable: json.boolean('playable'),
    eraIds: json.stringList('eraIds'),
  );

  final String id;
  final String name;
  final int order;

  /// False for realms that are announced but have no content yet.
  final bool playable;

  /// Era ids in evolution order.
  final List<String> eraIds;
}
