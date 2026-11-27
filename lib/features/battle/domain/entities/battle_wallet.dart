/// Battle Gold of one side. Income arrives in fractions (passive gold per
/// frame), so the balance is kept as a double and shown rounded down.
class BattleWallet {
  BattleWallet(int startingGold) : _balance = startingGold.toDouble();

  double _balance;

  int get gold => _balance.floor();

  void earn(double amount) {
    if (amount > 0) _balance += amount;
  }

  /// Spends [amount] if the whole-gold balance covers it.
  bool trySpend(int amount) {
    if (amount < 0 || gold < amount) return false;
    _balance -= amount;
    return true;
  }
}
