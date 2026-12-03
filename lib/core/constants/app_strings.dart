/// User-facing Vietnamese strings, kept in one place so they can move to a
/// localisation system later without hunting through widgets.
abstract final class AppStrings {
  static const appTitle = 'Project Evolution';
  static const titleTop = 'PROJECT';
  static const titleMain = 'EVOLUTION';

  static const modeMatch = 'Trận đấu';
  static const modeTrial = 'Thử thời';
  static const army = 'Quân đội';
  static const settings = 'Cài đặt';
  static const back = 'Quay lại';

  static String realmTagline(String realmName, int eraCount) => '$realmName · $eraCount thời tiến hóa';
  static String eraLabel(int order, String name) => 'Thời ${order.toString().padLeft(2, '0')} · $name';

  static const eraNotDesigned = 'Chưa thiết kế nhân vật';
  static const superUnit = 'Siêu lính';
  static const armyHint = 'Xem đội hình từng thời. Nâng cấp quân sẽ có ở giai đoạn sau.';

  static const settingsComingTitle = 'Cài đặt đang được xây dựng';
  static const settingsComingBody = 'Âm thanh, ngôn ngữ và chất lượng đồ họa sẽ có ở giai đoạn hoàn thiện.';

  static const pause = 'Tạm dừng';
  static const paused = 'Tạm dừng';
  static const resume = 'Tiếp tục';
  static const leaveBattle = 'Thoát trận';
  static const dragHint = 'Kéo ngang để xem toàn chiến trường';
  static const collapseHud = 'Thu gọn thanh quân';
  static const expandHud = 'Mở rộng thanh quân';
  static const battleUnavailable = 'Không mở được trận đấu';
  static const gold = 'Vàng';
  static String summonTooltip(String unitName, int cost) => 'Triệu hồi $unitName · $cost vàng';

  static const victory = 'Chiến thắng';
  static const defeat = 'Thất bại';
  static const victoryBody = 'Căn cứ đối phương đã sụp đổ.';
  static const defeatBody = 'Căn cứ của bạn đã bị phá hủy.';
  static const statDuration = 'Thời gian';
  static const statSummoned = 'Lính đã triệu hồi';
  static const statDefeated = 'Địch bị hạ';
  static const statLost = 'Lính đã mất';
  static const playAgain = 'Chơi lại';
  static const backToMenu = 'Về menu';

  static const build = 'Xây dựng';
  static const close = 'Đóng';
  static String levelLabel(int level) => 'Tầng $level';
  static String buildFloor(int level) => 'Xây tầng $level';
  static String sellFor(int value) => 'Bán +$value';
  static const emptySlot = 'Chọn súng/pháo để lắp:';
  static String turretStats(int damage, double perSecond, double range) =>
      'Sát thương $damage · ${perSecond.toStringAsFixed(1).replaceAll('.', ',')} phát/s · tầm ${range.round()}';
  static String beamStats(int damagePerSecond, double range) =>
      '$damagePerSecond sát thương/giây, nóng dần · tầm ${range.round()}';
  static const maxHeight = 'Căn cứ đã đủ tầng';

  static const evolve = 'Tiến hóa';
  static const finalEra = 'Thời cuối';
  static const nextEraLocked = 'Thời sau chưa mở';
  static String xpProgress(int xp, int needed) => '$xp / $needed KN';
  static String evolvedTo(String eraLabel) => 'Tiến hóa! $eraLabel';
  static String enemyEvolvedTo(String eraLabel) => 'Đối phương lên $eraLabel';
  static String enemyEra(int order) => 'Địch · Thời ${order.toString().padLeft(2, '0')}';
  static const enemyEraTooltip = 'Thời hiện tại của đối phương';
  static const eraAbility = 'Kỹ năng thời đại';
  static String abilityUnlocksIn(int seconds) => '${seconds}s';
  static String xpCost(int xp) => '$xp KN';
  static String abilityWithCost(String name, int xp) => xp > 0 ? '$name · tốn $xp KN' : name;
  static const statEra = 'Thời đạt tới';

  static const chooseRealm = 'Chọn khu vực';
  static const chooseEra = 'Chọn thời';
  static const comingSoon = 'Sắp ra mắt';
  static String matchSpan(int first, int last) =>
      'Thời ${first.toString().padLeft(2, '0')} → Thời ${last.toString().padLeft(2, '0')} trong một trận';
  static String matchPartial(int open, int total) => 'Đã mở $open/$total thời, các thời sau sắp ra mắt';
  static String trialCount(int count) => '$count thời để chọn';
  static const enterBattle = 'Vào trận';

  static const bootErrorTitle = 'Không tải được dữ liệu game';
  static const bootErrorBody =
      'File cấu hình trong bản cài đặt bị thiếu hoặc sai. Hãy cài lại game; nếu vẫn lỗi, gửi nội dung dưới đây cho nhóm phát triển.';
}
