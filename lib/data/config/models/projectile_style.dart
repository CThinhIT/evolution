/// How a shot looks in flight. Purely visual; damage rules live elsewhere.
enum ProjectileStyle {
  rock,
  javelin,
  fireSpear,
  boulder,
  arrow,
  fireArrow,
  bolt,
  heavyBolt,
  ember,
  sunBolt,
  chime,
  firePot,
  beam,
  meteor,
  falcon,
  bullet,
  cannonball,
  bomb,
  shell,

  /// A flame stream (beam turrets) or a ball of fire.
  flame,

  /// A rocket or guided missile with a flame tail and a smoke trail.
  missile,

  /// A stun grenade that goes off in a white flash.
  flashbang,

  /// A short violet bolt of light.
  laser,

  /// A ball of violet plasma.
  plasma,

  /// A railgun slug: a white-hot streak.
  rail,
}

/// Shots fired with gunpowder (or a rocket motor) leave a puff of smoke at
/// the muzzle.
bool isGunpowder(ProjectileStyle style) =>
    style == ProjectileStyle.bullet ||
    style == ProjectileStyle.cannonball ||
    style == ProjectileStyle.bomb ||
    style == ProjectileStyle.shell ||
    style == ProjectileStyle.missile;

/// Energy weapons glow violet where they hit instead of smoking.
bool isEnergy(ProjectileStyle? style) =>
    style == ProjectileStyle.laser || style == ProjectileStyle.plasma || style == ProjectileStyle.rail;
