import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/game_palette.dart';
import '../../../../data/config/models/ability_config.dart';
import '../../../../data/config/models/projectile_style.dart';
import '../../../../data/config/models/turret_config.dart';
import '../../../../data/config/models/unit_config.dart';
import '../../domain/entities/battle_setup.dart';
import '../../domain/entities/battle_side.dart';
import '../../domain/entities/battle_summary.dart';
import '../../domain/services/battle_economy.dart';
import '../../domain/services/combat_stats_resolver.dart';
import '../../domain/services/damage_calculator.dart';
import '../../domain/services/era_progression.dart';
import '../../domain/services/summon_policy.dart';
import '../ai/enemy_commander.dart';
import '../animation/rig_animator.dart';
import '../components/base_component.dart';
import '../components/battlefield_background.dart';
import '../effects/impact_effect.dart';
import '../effects/projectile_effect.dart';
import '../effects/skill_effects.dart';
import '../entities/combat_target.dart';
import '../entities/turret_component.dart';
import '../entities/unit_component.dart';
import '../systems/ability_system.dart';
import '../systems/base_build_system.dart';
import '../systems/battle_side_state.dart';
import '../systems/combat_system.dart';
import '../systems/skill_system.dart';
import '../systems/strike_queue.dart';
import '../systems/summon_system.dart';
import '../systems/turret_system.dart';
import '../systems/unit_registry.dart';
import 'art_library.dart';
import 'base_build_controller.dart';
import 'battle_hud_model.dart';
import 'battlefield_layout.dart';

/// The Flame side of a match. Owns the game loop, the world, the camera and
/// the battle systems.
///
/// Flutter talks to it through coarse calls ([summonForPlayer], [evolve],
/// [useAbility], the [BaseBuildController] methods, pause/resume) and reads
/// [hud], whose notifiers change only when a shown value changes. The match
/// result is reported once via [onBattleEnded].
class EvolutionBattleGame extends FlameGame with DragCallbacks implements BaseBuildController {
  EvolutionBattleGame({
    required this.setup,
    this.onBattleEnded,
    math.Random? random,
    this.loadArt = true,
    this.enemyAiEnabled = true,
  }) : layout = BattlefieldLayout(worldWidth: setup.battlefieldWidth),
       hud = BattleHudModel(
         roster: setup.playerRoster,
         startingGold: setup.startingGold,
         era: setup.playerEra,
         enemyEra: setup.enemyEra,
       ),
       _random = random ?? math.Random(),
       _economy = BattleEconomy(setup.rules);

  /// Longest simulated step; protects the simulation after a frame hitch.
  static const double _maxStep = 1 / 20;
  static const EraProgression _progression = EraProgression();

  final BattleSetup setup;
  final BattlefieldLayout layout;
  final BattleHudModel hud;
  final void Function(BattleSummary summary)? onBattleEnded;

  /// False in tests that do not need images.
  final bool loadArt;
  final bool enemyAiEnabled;

  final math.Random _random;
  final BattleEconomy _economy;
  final UnitRegistry registry = UnitRegistry();

  late final ArtLibrary _art;
  late final BaseComponent playerBase;
  late final BaseComponent enemyBase;
  late final BattleSideState playerState;
  late final BattleSideState enemyState;
  late final StrikeQueue strikes;
  late final SummonSystem _summons;
  late final CombatSystem _combat;
  late final TurretSystem _turrets;
  late final BaseBuildSystem _builds;
  late final AbilitySystem _abilities;

  /// The era abilities in play (mines on the field, riders on their way).
  AbilitySystem get abilities => _abilities;
  late final SkillSystem skills;
  late final BattlefieldBackground background;
  EnemyCommander? commander;

  double _elapsed = 0;
  BattleSummary? _summary;

  /// Set once a base has fallen; the simulation stops after that.
  BattleSummary? get summary => _summary;
  bool get isOver => _summary != null;
  double get elapsedSeconds => _elapsed;

  @override
  Color backgroundColor() => GamePalette.skyBottom;

  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = Anchor.topLeft;
    _art = ArtLibrary(images: images, assets: assets);

    playerState = BattleSideState(
      side: BattleSide.player,
      content: setup.contentOf(setup.playerEra),
      startingGold: setup.startingGold,
      incomeMultiplier: 1,
    );
    enemyState = BattleSideState(
      side: BattleSide.enemy,
      content: setup.contentOf(setup.enemyEra),
      startingGold: setup.startingGold,
      incomeMultiplier: setup.difficulty.aiIncomeMultiplier,
      xpMultiplier: setup.difficulty.aiEvolveXpMultiplier,
    );
    if (loadArt) {
      await _loadArt(playerState);
      await _loadArt(enemyState);
    }

    final maxLevels = setup.rules.turretSlotCosts.length;
    playerBase = _createBase(playerState, maxLevels);
    enemyBase = _createBase(enemyState, maxLevels);
    final bases = {BattleSide.player: playerBase, BattleSide.enemy: enemyBase};

    skills = SkillSystem(registry: registry, strikes: () => strikes, layout: layout, spawn: world.add);
    strikes = StrikeQueue(
      registry: registry,
      damage: DamageCalculator.fromRules(setup.rules),
      onRelease: _onRelease,
      onImpact: _onImpact,
      onKill: _onKill,
      onDamage: _onDamage,
      onUnitHit: skills.applyHit,
    );
    _summons = SummonSystem(
      registry: registry,
      policy: SummonPolicy(maxUnitsPerSide: setup.rules.maxUnitsPerSide),
      layout: layout,
      statsResolver: CombatStatsResolver(setup.difficulty, setup.eras),
      createAnimator: _unitAnimator,
      skillsOf: setup.skillsOf,
      spawn: world.add,
    );
    _combat = CombatSystem(registry: registry, bases: bases, strikes: strikes, skills: skills);
    _turrets = TurretSystem(registry: registry, bases: bases, strikes: strikes, spawn: world.add);
    _builds = BaseBuildSystem(rules: setup.rules, createTurret: _createTurret, spawn: world.add);
    _abilities = AbilitySystem(
      unlockSeconds: setup.rules.eraAbilityUnlockSeconds,
      enemyDamageMultiplier: setup.difficulty.enemyDamageMultiplier,
      layout: layout,
      registry: registry,
      strikes: strikes,
      random: _random,
      spawn: world.add,
      riderAnimator: _riderAnimator,
      deploy: _deploy,
      armyFull: _summons.armyFull,
    );
    if (enemyAiEnabled) {
      commander = EnemyCommander(
        profile: setup.aiProfile,
        decisionInterval: setup.difficulty.aiDecisionInterval,
        random: _random,
        hooks: _EnemyHooks(this),
      );
    }

    background = BattlefieldBackground(
      layout: layout,
      viewLeft: () => scrollX,
      viewWidth: () => visibleWorldWidth,
      style: setup.playerEra.backdrop,
    );
    await world.addAll([background, playerBase, enemyBase]);
    _fitCamera();
    _publishHud();
  }

  /// Loads the art of every era this side can reach in this match, so
  /// evolving never waits on disk.
  Future<void> _loadArt(BattleSideState state) async {
    for (final era in setup.reachableFrom(state.era)) {
      await _art.loadBase(era.id, state.side);
      final content = setup.contentOf(era);
      for (final unit in content.roster) {
        await _art.loadUnit(unit, state.side);
      }
      for (final turret in content.turrets) {
        await _art.loadTurret(turret, state.side);
      }
    }
  }

  BaseComponent _createBase(BattleSideState state, int maxLevels) => BaseComponent(
    side: state.side,
    displayName: state.era.baseName,
    maxHp: state.era.baseMaxHp,
    maxLevels: maxLevels,
    position: layout.basePosition(state.side),
    size: layout.baseSize,
    groundArt: _art.baseGround(state.era.id, state.side),
    floorArt: _art.baseFloor(state.era.id, state.side),
  );

  RigAnimator? _unitAnimator(UnitConfig unit, BattleSide side) {
    final clips = setup.animations[unit.animationSet];
    final art = _art.unit(unit, side);
    return art == null || clips == null ? null : art.animate(clips);
  }

  /// A charge rider looks like a ghost of its era's fast striker unit.
  RigAnimator? _riderAnimator(BattleSide side, AbilityConfig ability) {
    final roster = setup.content[ability.eraId]?.roster ?? const <UnitConfig>[];
    for (final unit in roster) {
      if (unit.role == UnitRole.striker) return _unitAnimator(unit, side);
    }
    return null;
  }

  /// Lands an airdrop's paratrooper: a free [unitId] unit for [side] that
  /// floats down from the transport plane onto [x].
  bool _deploy(BattleSide side, String unitId, double x) {
    if (isOver) return false;
    for (final content in setup.content.values) {
      for (final unit in content.roster) {
        if (unit.id != unitId) continue;
        final height = BattlefieldLayout.groundY - AbilitySystem.planeY - 30;
        return _summons.deploy(side, unit, x, dropHeight: height);
      }
    }
    return false;
  }

  TurretComponent _createTurret(TurretConfig config, BaseComponent base, int level) {
    final clips = setup.animations[config.animationSet];
    final art = _art.turret(config, base.side);
    return TurretComponent(
      config: config,
      side: base.side,
      animator: art == null || clips == null ? null : art.animate(clips),
      standPoint: base.turretStandPoint(level),
    );
  }

  BattleSideState _stateOf(BattleSide side) => side == BattleSide.player ? playerState : enemyState;
  BaseComponent _baseOf(BattleSide side) => side == BattleSide.player ? playerBase : enemyBase;

  // Summoning -------------------------------------------------------------

  /// Called by the HUD. Returns why the summon was refused, if it was.
  SummonBlock summonForPlayer(UnitConfig unit) => summon(BattleSide.player, unit);

  /// Summons [unit] for [side] under the normal rules (gold, cooldown, caps).
  SummonBlock summon(BattleSide side, UnitConfig unit) {
    if (!isLoaded || isOver) return SummonBlock.unavailable;
    final state = _stateOf(side);
    if (!state.roster.contains(unit)) return SummonBlock.unavailable;
    final result = _summons.summon(state, unit);
    _publishHud();
    return result;
  }

  // Evolution --------------------------------------------------------------

  EvolveBlock evolveCheck(BattleSide side) {
    if (!isLoaded || isOver) return EvolveBlock.unavailable;
    final state = _stateOf(side);
    final next = setup.nextEra(state.era);
    if (side == BattleSide.enemy &&
        next != null &&
        state.era.order - playerState.era.order >= setup.difficulty.aiMaxEraLead) {
      return EvolveBlock.aiLeadCapped;
    }
    return _progression.check(
      current: state.era,
      next: next,
      nextDesigned: next != null && setup.content.containsKey(next.id),
      xp: state.xp,
      multiplier: state.xpMultiplier,
    );
  }

  /// Moves [side] to its next era: new units, turrets, ability and base,
  /// with the base keeping its share of HP. Units and turrets already on
  /// the field stay as they are. When the player evolves, an AI that is not
  /// ahead evolves first: the AI always reaches an era before the player.
  EvolveBlock evolve(BattleSide side) {
    final block = evolveCheck(side);
    if (block != EvolveBlock.none) return block;
    if (side == BattleSide.player) _keepAiAhead(force: true);
    _enterNextEra(side);
    return EvolveBlock.none;
  }

  /// The AI must stay ahead of the player. Once the player's XP bar is
  /// `aiEvolveLeadAt` full (or the player is evolving right now, [force]),
  /// an AI that is not already in a later era evolves at once, whatever its
  /// own XP; it keeps whatever XP it has beyond the threshold.
  void _keepAiAhead({bool force = false}) {
    if (commander == null || isOver) return;
    if (!force) {
      final needed = _progression.xpNeeded(playerState.era);
      if (needed == null || playerState.xp < needed * setup.difficulty.aiEvolveLeadAt) return;
    }
    while (enemyState.era.order <= playerState.era.order) {
      final block = evolveCheck(BattleSide.enemy);
      if (block != EvolveBlock.none && block != EvolveBlock.notEnoughXp) return;
      _enterNextEra(BattleSide.enemy);
    }
  }

  void _enterNextEra(BattleSide side) {
    final state = _stateOf(side);
    final base = _baseOf(side);
    final next = setup.nextEra(state.era)!;
    final needed = _progression.xpNeeded(state.era, multiplier: state.xpMultiplier)!;
    state
      ..xp = math.max(0, state.xp - needed)
      ..enterEra(setup.contentOf(next));
    base.enterEra(
      displayName: next.baseName,
      maxHp: next.baseMaxHp,
      hp: _progression.scaleHp(hp: base.currentHp, oldMax: base.maxHp, newMax: next.baseMaxHp),
      groundArt: _art.baseGround(next.id, side),
      floorArt: _art.baseFloor(next.id, side),
    );
    for (var level = 0; level < base.turrets.length; level++) {
      base.turrets[level]?.position = base.turretStandPoint(level);
    }
    world.add(
      ImpactEffect(
        at: Vector2(base.position.x + base.width / 2, base.position.y + base.height / 2),
        radius: base.width,
        fiery: false,
      ),
    );
    if (side == BattleSide.player) {
      background.showStyle(next.backdrop);
      hud
        ..setRoster(state.roster)
        ..baseChanged()
        ..evolutions.value += 1;
    }
    _publishHud();
  }

  // Era ability ------------------------------------------------------------

  AbilityBlock useAbility(BattleSide side) {
    if (!isLoaded || isOver) return AbilityBlock.unavailable;
    final result = _abilities.use(_stateOf(side), _elapsed);
    _publishHud();
    return result;
  }

  /// Opposing units within [range] world units in front of [side]'s base.
  int threatsNear(BattleSide side, double range) {
    final front = _baseOf(side).frontX;
    var count = 0;
    for (final unit in registry.aliveOf(side.opponent)) {
      if (forwardGap(side, front, unit.frontX) <= range) count++;
    }
    return count;
  }

  // Base building (BaseBuildController) ------------------------------------

  @override
  String get baseName => isLoaded ? playerBase.displayName : setup.playerEra.baseName;

  @override
  int get baseLevels => isLoaded ? playerBase.levels : 1;

  @override
  int get maxBaseLevels => setup.rules.turretSlotCosts.length;

  @override
  int? get nextFloorCost => isLoaded ? _builds.nextFloorCost(playerBase) : null;

  @override
  List<TurretConfig> get turretOptions => isLoaded ? playerState.turrets : setup.playerTurrets;

  @override
  TurretConfig? turretAt(int level) => isLoaded ? playerBase.turrets[level]?.config : null;

  @override
  int sellValue(TurretConfig turret) => (turret.cost * setup.rules.turretSellRefundRatio).floor();

  @override
  BuildBlock buildFloor() => buildFloorFor(BattleSide.player);

  @override
  BuildBlock buildTurret(int level, TurretConfig turret) => buildTurretFor(BattleSide.player, level, turret);

  @override
  BuildBlock sellTurret(int level) => _afterBuild(
    BattleSide.player,
    isLoaded && !isOver ? _builds.sellTurret(playerState, playerBase, level) : BuildBlock.unavailable,
  );

  BuildBlock buildFloorFor(BattleSide side) => _afterBuild(
    side,
    isLoaded && !isOver ? _builds.buildFloor(_stateOf(side), _baseOf(side)) : BuildBlock.unavailable,
  );

  BuildBlock buildTurretFor(BattleSide side, int level, TurretConfig turret) => _afterBuild(
    side,
    isLoaded && !isOver ? _builds.buildTurret(_stateOf(side), _baseOf(side), level, turret) : BuildBlock.unavailable,
  );

  BuildBlock _afterBuild(BattleSide side, BuildBlock result) {
    if (result == BuildBlock.none && side == BattleSide.player) {
      hud.baseChanged();
      _publishHud();
    }
    return result;
  }

  /// Enemy base investment: fill the lowest empty slot with a random
  /// affordable turret; with every slot filled, add a floor.
  bool _enemyTryBuild() {
    final base = enemyBase;
    for (var level = 0; level < base.levels; level++) {
      if (base.turrets[level] != null) continue;
      final options = [
        for (final turret in enemyState.turrets)
          if (enemyState.wallet.gold >= turret.cost) turret,
      ];
      if (options.isEmpty) return false;
      return buildTurretFor(BattleSide.enemy, level, options[_random.nextInt(options.length)]) == BuildBlock.none;
    }
    return buildFloorFor(BattleSide.enemy) == BuildBlock.none;
  }

  // Simulation --------------------------------------------------------------

  @override
  void update(double dt) {
    if (isLoaded && !isOver) {
      final step = math.min(dt, _maxStep);
      _elapsed += step;
      _tickSide(playerState, step);
      _tickSide(enemyState, step);
      commander?.update(step);
      skills.update(step);
      _combat.update(step);
      _turrets.update(step);
      _abilities.update(step);
      strikes.update(step);
      _keepAiAhead();
      _checkForWinner();
      _publishHud();
    }
    super.update(dt);
  }

  void _tickSide(BattleSideState state, double step) {
    state.wallet.earn(_economy.passiveIncome(state.era, step, multiplier: state.incomeMultiplier));
    state.tickCooldowns(step);
  }

  double _onRelease(Strike strike) {
    final style = strike.projectile ?? ProjectileStyle.rock;
    if (isGunpowder(style)) {
      world.add(SmokePuffEffect(at: strike.origin.muzzlePosition, puff: style == ProjectileStyle.bullet ? 0.7 : 1.3));
    }
    final effect = ProjectileEffect(
      from: strike.origin.muzzlePosition,
      to: Vector2(strike.impactX, strike.impactY),
      style: strike.projectile ?? ProjectileStyle.rock,
      side: strike.side,
    );
    world.add(effect);
    return effect.flightTime;
  }

  void _onImpact(Strike strike) {
    final splash = strike.mode == TurretMode.splash;
    if (strike.projectile == ProjectileStyle.flashbang) {
      world.add(
        FlashBurstEffect(at: Vector2(strike.impactX, strike.impactY), radius: math.max(40, strike.splashRadius)),
      );
      return;
    }
    world.add(
      ImpactEffect(
        at: Vector2(strike.impactX, strike.impactY),
        radius: splash ? strike.splashRadius : 18,
        energy: isEnergy(strike.projectile),
        fiery:
            splash ||
            strike.projectile == ProjectileStyle.ember ||
            strike.projectile == ProjectileStyle.sunBolt ||
            strike.projectile == ProjectileStyle.fireArrow ||
            strike.projectile == ProjectileStyle.cannonball ||
            strike.projectile == ProjectileStyle.bomb ||
            strike.projectile == ProjectileStyle.shell ||
            strike.projectile == ProjectileStyle.missile ||
            strike.projectile == ProjectileStyle.fireball ||
            strike.projectile == ProjectileStyle.lavaBomb,
      ),
    );
  }

  void _onKill(UnitComponent victim, BattleSide killerSide, UnitComponent? by) {
    skills.onKill(by);
    final killer = _stateOf(killerSide);
    final loser = _stateOf(killerSide.opponent);
    killer
      ..kills += 1
      ..xp += _economy.killXp(victim.config)
      ..wallet.earn(_economy.killReward(victim.config, multiplier: killer.incomeMultiplier));
    loser.losses += 1;
  }

  void _onDamage(BattleSide attackerSide, CombatTarget target, int dealt) {
    if (target is BaseComponent) _stateOf(attackerSide).xp += _economy.baseDamageXp(dealt);
  }

  void _checkForWinner() {
    if (!enemyBase.isAlive) {
      _finish(BattleOutcome.victory);
    } else if (!playerBase.isAlive) {
      _finish(BattleOutcome.defeat);
    }
  }

  void _finish(BattleOutcome outcome) {
    final summary = BattleSummary(
      outcome: outcome,
      duration: Duration(milliseconds: (_elapsed * 1000).round()),
      unitsSummoned: playerState.unitsSummoned,
      enemiesDefeated: playerState.kills,
      unitsLost: playerState.losses,
      eraReached: AppStrings.eraLabel(playerState.era.order, playerState.era.name),
    );
    _summary = summary;
    onBattleEnded?.call(summary);
  }

  void _publishHud() {
    final state = playerState;
    hud.gold.value = state.wallet.gold;
    for (final unit in state.roster) {
      hud.publishSlot(
        unit.id,
        isOver ? SummonBlock.unavailable : _summons.check(state, unit),
        state.cooldownOf(unit.id),
        unit.summonCooldown,
      );
    }
    hud.publishEra(state.era, state.xp, _progression.xpNeeded(state.era), evolveCheck(BattleSide.player));
    hud.enemyEra.value = enemyState.era;
    final ability = state.ability;
    hud.publishAbility(
      ability?.localName,
      isOver ? AbilityBlock.unavailable : _abilities.check(state, _elapsed),
      state.abilityCooldown,
      ability?.cooldown ?? 0,
      setup.rules.eraAbilityUnlockSeconds - _elapsed,
      xpCost: state.abilityXpCost,
    );
  }

  // Camera ------------------------------------------------------------------

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _fitCamera();
  }

  /// Zooms so the world height fills the screen, then re-clamps the scroll.
  void _fitCamera() {
    if (size.y <= 0) return;
    camera.viewfinder.zoom = size.y / BattlefieldLayout.worldHeight;
    scrollTo(camera.viewfinder.position.x);
  }

  /// Width of the world currently visible, in world units.
  double get visibleWorldWidth => size.x / camera.viewfinder.zoom;

  /// Left edge of the visible area, in world units.
  double get scrollX => camera.viewfinder.position.x;

  /// Moves the camera so [worldX] is the left edge of the screen, clamped to
  /// the battlefield. Centres the field when the screen is wider than it.
  void scrollTo(double worldX) {
    final maxScroll = layout.worldWidth - visibleWorldWidth;
    final x = maxScroll <= 0 ? maxScroll / 2 : worldX.clamp(0.0, maxScroll);
    camera.viewfinder.position = Vector2(x, 0);
  }

  /// Pans by a screen-space distance, e.g. a finger drag.
  void panByScreenPixels(double dx) => scrollTo(scrollX - dx / camera.viewfinder.zoom);

  @override
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    panByScreenPixels(event.canvasDelta.x);
  }
}

/// Gives the enemy commander the same actions the player has.
class _EnemyHooks implements EnemyCommandHooks {
  _EnemyHooks(this._game);

  final EvolutionBattleGame _game;

  @override
  List<UnitConfig> get roster => _game.enemyState.roster;

  @override
  SummonBlock check(UnitConfig unit) => _game._summons.check(_game.enemyState, unit);

  @override
  SummonBlock summon(UnitConfig unit) => _game.summon(BattleSide.enemy, unit);

  @override
  bool tryEvolve() => _game.evolve(BattleSide.enemy) == EvolveBlock.none;

  @override
  bool get abilityReady => _game._abilities.check(_game.enemyState, _game._elapsed) == AbilityBlock.none;

  @override
  bool useAbility() => _game.useAbility(BattleSide.enemy) == AbilityBlock.none;

  @override
  int threatsWithin(double range) => _game.threatsNear(BattleSide.enemy, range);

  @override
  bool tryBuild() => _game._enemyTryBuild();

  @override
  int get armySize => _game.registry.count(BattleSide.enemy);
}
