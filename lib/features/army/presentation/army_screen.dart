import 'package:flutter/material.dart';

import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/game_palette.dart';
import '../../../core/utils/ui_scale.dart';
import '../../../data/config/game_catalog.dart';
import '../../../data/config/models/era_config.dart';
import '../../../data/config/models/realm_config.dart';
import '../../../data/config/models/skill_config.dart';
import '../../../data/config/models/unit_config.dart';
import '../../../shared/widgets/game_panel.dart';
import '../../../shared/widgets/screen_frame.dart';
import '../../../shared/widgets/unit_role_style.dart';

/// Read-only roster of a realm, one section per era. Upgrades come later.
class ArmyScreen extends StatelessWidget {
  const ArmyScreen({super.key, required this.catalog, required this.realm});

  final GameCatalog catalog;
  final RealmConfig realm;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final eras = catalog.erasOf(realm);
    return ScreenFrame(
      title: '${AppStrings.army} · ${realm.name}',
      child: ListView.separated(
        padding: EdgeInsets.only(bottom: 12 * scale),
        itemCount: eras.length + 1,
        separatorBuilder: (_, _) => SizedBox(height: 14 * scale),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Text(AppStrings.armyHint, style: AppTextStyles.hud(scale));
          }
          final era = eras[index - 1];
          return _EraSection(era: era, roster: catalog.rosterOf(era), skillsOf: catalog.skillsOf);
        },
      ),
    );
  }
}

class _EraSection extends StatelessWidget {
  const _EraSection({required this.era, required this.roster, required this.skillsOf});

  final EraConfig era;
  final List<UnitConfig> roster;
  final List<SkillConfig> Function(UnitConfig unit) skillsOf;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    return GamePanel(
      padding: EdgeInsets.all(12 * scale),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.eraLabel(era.order, era.name), style: AppTextStyles.panelTitle(scale)),
          SizedBox(height: 10 * scale),
          if (era.designed && roster.isNotEmpty)
            Row(
              children: [
                for (final unit in roster)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3 * scale),
                      child: _UnitTile(unit: unit, skills: skillsOf(unit)),
                    ),
                  ),
              ],
            )
          else
            Text(AppStrings.eraNotDesigned, style: AppTextStyles.body(scale).copyWith(color: GamePalette.woodDark)),
        ],
      ),
    );
  }
}

class _UnitTile extends StatelessWidget {
  const _UnitTile({required this.unit, required this.skills});

  final UnitConfig unit;
  final List<SkillConfig> skills;

  @override
  Widget build(BuildContext context) {
    final scale = context.uiScale;
    final small = AppTextStyles.label(scale).copyWith(fontSize: 11 * scale);
    return Container(
      padding: EdgeInsets.all(8 * scale),
      decoration: BoxDecoration(
        color: unit.isSuper ? GamePalette.amberLight : GamePalette.bone,
        borderRadius: BorderRadius.circular(12 * scale),
        border: Border.all(color: GamePalette.ink, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(unit.role.icon, size: 18 * scale, color: GamePalette.woodDark),
              SizedBox(width: 4 * scale),
              Expanded(
                child: Text(unit.role.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
              ),
            ],
          ),
          SizedBox(height: 6 * scale),
          Text(
            unit.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.label(scale).copyWith(fontSize: 13 * scale),
          ),
          Text(
            unit.localName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: small.copyWith(fontWeight: FontWeight.w600, color: GamePalette.woodDark),
          ),
          SizedBox(height: 4 * scale),
          Text('${unit.summonCost} vàng', style: small.copyWith(color: GamePalette.amberDark)),
          for (final skill in skills)
            Tooltip(
              message: skill.description,
              triggerMode: TooltipTriggerMode.tap,
              child: Padding(
                padding: EdgeInsets.only(top: 3 * scale),
                child: Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded, size: 12 * scale, color: GamePalette.amberDark),
                    SizedBox(width: 3 * scale),
                    Expanded(
                      child: Text(skill.localName, maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
