import '../../../../data/config/models/ability_config.dart';
import '../../../../data/config/models/era_config.dart';
import '../../../../data/config/models/turret_config.dart';
import '../../../../data/config/models/unit_config.dart';

/// What a side gets while it is in [era]: summonable units, buildable
/// turrets and the era ability.
class EraContent {
  const EraContent({required this.era, required this.roster, required this.turrets, required this.ability});

  final EraConfig era;

  /// Regular units, then the super unit: the order of the summon bar.
  final List<UnitConfig> roster;
  final List<TurretConfig> turrets;
  final AbilityConfig? ability;
}
