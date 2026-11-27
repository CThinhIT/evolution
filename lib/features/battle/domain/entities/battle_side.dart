enum BattleSide {
  player,
  enemy;

  BattleSide get opponent => this == player ? enemy : player;
}
