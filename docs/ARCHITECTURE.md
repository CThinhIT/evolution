# Project Evolution – Kiến trúc

Cập nhật: 2026-11-26 · Thời 03 – Trung Cổ đã vào game (trận đi được Thời 01 → 03) · Giai đoạn 3 – Vòng tiến hóa (XP, tiến hóa trong trận, kỹ năng thời đại, kỹ năng riêng của lính, AI theo profile luôn lên đời trước người chơi). Thiết kế game xem `docs/design/game_design.md`.

## 1. Công nghệ

| Thành phần | Package | Ghi chú |
|---|---|---|
| UI, điều hướng | Flutter 3.41 / Dart 3.11 | Navigator với route có tên, chuyển cảnh `GamePageRoute` |
| Chiến trường | `flame` 1.38 | Game loop, camera, component |
| Trạng thái cấp app | `flutter_bloc` 9 | Chỉ sự kiện thô: đang chạy, tạm dừng, kết thúc |
| Dependency injection | `get_it` 9 | Chỉ dùng ở `core/di` và bootstrap; màn hình nhận phụ thuộc qua constructor |
| So sánh state | `equatable` 3 | Cho state của Cubit |
| Test game | `flame_test` 2.3 | `testWithGame`, `initializeGame` |
| Công cụ art | Python 3 + Chrome headless | `tools/build_art.py`, không cần thư viện Python ngoài |

Chưa cài (thêm đúng giai đoạn cần): `drift` + `build_runner` (giai đoạn 5), `flame_audio` (giai đoạn 7), `flutter_gen` (khi asset nhiều lên), `shared_preferences` (khi làm Cài đặt), SDK backend (giai đoạn 6).

## 2. Cấu trúc thư mục

```text
lib/
├── app/                          bootstrap, MaterialApp, router, theme, màn lỗi khởi động
├── core/                         chuỗi hiển thị, DI, lỗi, bảng màu, hệ số co giãn UI
├── data/config/                  JSON → model → GameCatalog, kèm validator
│   └── models/                   realm, era, unit, turret, stage, difficulty, battle_rules,
│                                 animation (Keyframes, PartTrack, AnimationClip, AnimationLibrary),
│                                 ability, ai_profile, skill
├── features/
│   ├── home/presentation/        Main Menu
│   ├── realm/presentation/       Chọn màn
│   ├── army/presentation/        Đội hình theo thời (chỉ xem)
│   ├── settings/presentation/    Placeholder
│   └── battle/
│       ├── domain/               ← Dart thuần, không Flame
│       │   ├── entities/         BattleSide, BattleSetup, EraContent, CombatStats, BattleWallet, BattleSummary,
│       │   │                     StatusEffects (choáng, đốt, buff, khiên…), UnitSkills (bộ đếm kỹ năng)
│       │   ├── services/         DamageCalculator, BattleEconomy, SummonPolicy, CombatStatsResolver,
│       │   │                     EraProgression (XP cần, chặn tiến hóa, quy đổi máu căn cứ)
│       │   └── usecases/         PrepareBattle
│       ├── engine/               ← Flame
│       │   ├── animation/        Rig (đọc .rig.json), RigAnimator (phát clip, vẽ bộ phận)
│       │   ├── ai/               UnitBrain (state machine), EnemyCommander (AI địch theo profile)
│       │   ├── components/       BattlefieldBackground (nền động nhiều lớp), BackdropTheme, BaseComponent (nhà nhiều tầng)
│       │   ├── entities/         UnitComponent, TurretComponent, ChargeRider, CombatTarget/ShotOrigin
│       │   ├── effects/          ProjectileEffect (15 kiểu đạn, gồm thiên thạch, tên lửa, sóng chuông, chim ưng), ImpactEffect,
│       │   │                     SkillRingEffect, BeamFlashEffect
│       │   ├── systems/          UnitRegistry, CombatSystem, StrikeQueue, TurretSystem,
│       │   │                     SummonSystem, BaseBuildSystem, AbilitySystem, SkillSystem, BattleSideState
│       │   └── game/             EvolutionBattleGame, ArtLibrary, BattlefieldLayout, UnitMetrics,
│       │                         BattleHudModel, BaseBuildController, màu phe
│       └── presentation/         BattleScreen, BattleCubit, BattleHud (kèm chip thời của địch), EraPanel,
│                                 AbilityButton, EvolveBanner, SummonCard, BuildPanel, PauseOverlay,
│                                 BattleResultOverlay
└── shared/widgets/               GameButton, GamePanel, GameBackdrop (nền menu động), ScreenFrame…

assets/configs/                   realms, eras, units, skills, turrets, animations, abilities,
                                  ai_profiles, difficulties, stages, battle_rules
assets/images/units/<eraId>/      <unit>_player.png, <unit>_enemy.png (atlas), <unit>.rig.json, <unit>_portrait.png
assets/images/turrets/<eraId>/    giống units
assets/images/bases/<eraId>/      base_ground_*, base_floor_* (+ .rig.json chứa dữ liệu xếp tầng)
tools/build_art.py                sinh toàn bộ atlas + rig từ concept SVG
docs/design/                      thiết kế game và concept SVG (nguồn của art)
docs/screenshots/                 ảnh chụp kiểm tra trên máy ảo
```

## 3. Luồng dữ liệu

```text
assets/configs/*.json → GameConfigRepository (parse + validate) → GameCatalog
                                                                     │
StageSelect → PrepareBattle(stageId, difficultyId) ──────────────────┘
        │  BattleSetup (stage, thời xuất phát hai phe, EraContent của mọi thời đã thiết kế,
        │              kỹ năng của từng lính, AI profile, độ khó, luật, animation)
        ▼
BattleScreen ── tạo một lần ──► EvolutionBattleGame (Flame)
   │                                 │ onLoad: ArtLibrary nạp atlas + rig của hai phe
   │                                 │ mỗi frame:
   │                                 │  1. thu nhập, cooldown triệu hồi và kỹ năng (BattleSideState)
   │                                 │  2. EnemyCommander: tiến hóa → kỹ năng → siêu lính → xây → ra quân
   │                                 │  3. SkillSystem: hiệu ứng trạng thái, đốt, hồi máu/khiên/gầm, thế thủ, đội hình, tia
   │                                 │  4. CombatSystem: sắp hàng → UnitBrain.think → đi / bắt đầu đánh (+ đòn kỹ năng)
   │                                 │  5. TurretSystem: súng/pháo nhắm lính địch đầu hàng
   │                                 │  6. AbilitySystem: thiên thạch rơi, chiến xa lao qua
   │                                 │  7. StrikeQueue: vung tay → (đạn bay) → trúng → sát thương → choáng/đốt/hất lùi → vàng + XP
   │                                 │  8. AI dẫn trước: địch chưa vượt thời người chơi mà thanh XP người chơi đủ đầy → địch lên thời
   │                                 │  9. kiểm tra căn cứ → BattleSummary; ghi BattleHudModel
   ├── BattleHud ◄── ValueListenable (vàng, nút triệu hồi, thời + XP, kỹ năng, thời của địch)
   │      └── nút Tiến hóa → game.evolve(player); nút kỹ năng → game.useAbility(player)
   ├── BuildPanel ◄── baseRevision + vàng; gọi game.buildFloor / buildTurret / sellTurret
   └── BattleCubit ◄── onBattleEnded → Thắng/Thua; pause/resume → pauseEngine/resumeEngine
```

## 4. Animation (cutout)

- **Nguồn:** mỗi concept SVG chia thành các bộ phận `<g data-part data-pivot data-parent>` (tay, chân, thân, đầu, vũ khí…). Pivot là khớp xoay; parent tạo chuỗi khớp (vũ khí theo tay, tay theo thân).
- **Build:** `python tools/build_art.py` mở một trang trong Chrome headless, vẽ từng bộ phận riêng lên canvas, cắt sát viền, xếp vào một atlas cho mỗi màu phe, ghi `.rig.json` (thứ tự vẽ, pivot, parent, vị trí trong atlas). Kèm ảnh chân dung cho HUD. Khoảng 2 giây cho toàn bộ art.
- **Clip:** `assets/configs/animations.json`, mỗi bộ (biped_swing, biped_throw, biped_thrust, biped_bow, biped_cast, biped_shield, quadruped, chariot, cavalry, mammoth, colossus, siege, turret_swing/recoil/tilt) gồm idle, walk, attack, hurt, death. Keyframe xoay, dời, co giãn (`scaleX`, `scaleY`, quanh khớp; root co giãn quanh bàn chân) và alpha theo thời gian chuẩn hóa 0..1. Bộ con kế thừa bộ cha (`extends`).
- **Đường cong:** mặc định `smooth` (Catmull-Rom): chuyển động chảy qua các khoá chứ không dừng ở từng khoá; clip lặp nối mượt qua điểm cuối/đầu; clip một lần vẫn bắt đầu và kết thúc ở trạng thái nghỉ. `ease` dừng ở mỗi khoá như kiểu cũ, `linear` cho bánh xe. Alpha luôn đi khoá-tới-khoá, không vượt 0..1.
- **Squash & stretch:** thở khi đứng (nở 2%), nhún theo bước chân, gồng trước đòn (bẹp xuống) rồi vươn ra đúng lúc trúng, bị đánh thì bẹp ngang và giật lùi, chết thì nảy nhẹ rồi nằm im. Đơn vị lớn (ma mút, khổng tượng, xe, ngựa, tháp công thành) co giãn một nửa. Bệ súng/pháo nhún khi bắn.
- **Chạy:** `RigAnimator` giữ tư thế trong mảng số dùng lại mỗi frame, áp root → chuỗi cha → con rồi `drawImageRect` từng bộ phận. Không cấp phát trong vòng vẽ ngoài `Color` cho độ trong suốt.
- **Chuyển clip mượt:** đổi clip (đứng ↔ đi ↔ đánh ↔ chết) thì hoà từ tư thế đang thấy sang clip mới trong 0,16 giây (đòn đánh 0,06 giây để vẫn trúng đúng lúc, súng/pháo 0,04 giây). Mỗi lính thở theo nhịp riêng (lệch pha và nhanh/chậm ±10%) nên cả đội không nhún cùng lúc.
- **Hiệu ứng lính:** xuất hiện thì nảy lên từ chân (hơi vượt 1 rồi về) kèm vòng bụi; trúng đòn chớp trắng rồi mờ dần qua 3 nấc; chết mờ dần trong 0,6 giây.
- **Đồng bộ:** clip đi được tăng/giảm tốc theo `stride` để chân khớp tốc độ di chuyển; clip đánh được kéo giãn để khung `impact` trùng đúng `attackWindup` của lính — lúc đó `StrikeQueue` mới gây sát thương hoặc thả đạn. Trúng đòn chồng clip hurt + chớp trắng; chết phát clip death rồi mờ dần.
- **Đổi art:** sửa SVG → chạy lại `build_art.py`. Code không cần đổi nếu giữ tên bộ phận.

## 4b. Nền động

- **Chiến trường** (`BattlefieldBackground`): trời và mặt trời có quầng thở, tia nắng xoay chậm; mây trôi theo gió; cảnh xa của từng thời; ba lớp đồi; cây đung đưa trên đồi gần; mặt đất có sỏi và cỏ ngả theo gió (có cơn gió quét qua); thỉnh thoảng có đàn chim bay ngang; hạt bay trong không khí. Chỉ vẽ phần đang thấy trên màn hình.
- **Parallax:** mỗi lớp đi theo một phần chuyển động của camera (mây 12%, cảnh xa 22%, đồi xa 38%, đồi giữa 58%, đồi gần và cây 80%, mặt đất 100%), nên kéo chiến trường thấy có chiều sâu.
- **Theo thời:** `eras.json` có `backdrop` cho mỗi thời: `volcano` (Thời 01: núi lửa bốc khói, miệng dung nham sáng nhịp, than hồng bay lên), `sunTemple` (Thời 02: kim tự tháp bậc và tháp đá, chóp vàng loé nắng, bụi vàng), `castle` (Thời 03: lâu đài có cờ bay, không khí mát, phấn hoa trắng), `plains` cho thời chưa thiết kế. `BackdropTheme` giữ màu trời, đồi, cây, hạt cho từng kiểu. Khi người chơi lên thời, nền chuyển dần sang cảnh mới trong 2,4 giây.
- **Menu** (`GameBackdrop`): tia nắng xoay, mây trôi, đàn chim, đồi trôi rất chậm, cỏ lay, bụi bay. Đứng yên khi hệ điều hành bật giảm chuyển động (test điều hướng bật chế độ này để `pumpAndSettle` dừng được).

## 5. Cơ chế chiến đấu

- **Một làn.** Mọi lính và súng/pháo nhắm vào lính đầu hàng đối phương; lính hết đối thủ thì đánh căn cứ. Súng/pháo không bắn căn cứ.
- **Xếp hàng.** Lính dừng sau đồng đội phía trước (`CombatSystem.spacing`); lính đánh xa bắn qua đầu đồng đội.
- **State machine** (`UnitBrain`): idle · findTarget · move · attack · stunned · dead. Lính bị choáng đứng yên, không đánh, đồng hồ đánh cũng dừng.
- **Nhịp đòn** (`StrikeQueue`): kích hoạt → vung tay (`attackWindup`) → thả đạn (lính đánh xa, súng/pháo) → bay → trúng. Người đánh chết trước khi thả thì đòn bị hủy; mục tiêu chết trước thì đòn trượt. Đối tượng trong hàng đợi được dùng lại (pool).
- **Kiểu sát thương súng/pháo:** single, splash (mọi lính trong bán kính điểm nổ), pierce (mục tiêu + lính ngay sau trong 140 đơn vị), beam (sát thương liên tục mỗi 0,2 giây, nóng dần khi giữ cùng mục tiêu).
- **Sát thương:** `attack × K / (K + defense)`, K = `defenseScaling` (50), tối thiểu `minimumDamage`. Sau đó lính nhận đòn trừ tiếp theo kỹ năng: chặn đòn xa → giảm sát thương đòn xa → thế thủ → khiên hút (xem mục 7). Đòn có đạn (lính đánh xa, súng/pháo, thiên thạch, tia) tính là đòn xa.
- **Nhà nhiều tầng** (`BaseComponent`, `BaseBuildSystem`): tầng trệt có sẵn; tầng 2, 3 giá `turretSlotCosts`. Vị trí xếp tầng và chỗ đứng của súng/pháo đọc từ `data-stack-top`, `data-stack-x`, `data-turret-anchor` trong SVG; phe địch lật gương.
- **Độ khó** nhân máu/sát thương lính địch, thu nhập AI và nhịp ra quyết định AI.
- **Công bằng:** phe được xử lý trước đổi luân phiên mỗi frame. Bước mô phỏng tối đa 1/20 giây.
- **AI địch:** xem mục 6.

## 6. Vòng tiến hóa

- **XP** (`BattleEconomy`, `StrikeQueue.onKill/onDamage`): hạ một lính được `killXpRatio` × giá lính (2×), gây sát thương lên căn cứ địch được `baseDamageXpRatio` × sát thương (0,5). Súng/pháo và kỹ năng hạ lính cũng tính XP.
- **Tiến hóa** (`EraProgression`, `EvolutionBattleGame.evolve`): đủ `xpToEvolve` của thời hiện tại thì bấm Tiến hóa. XP bị trừ đúng ngưỡng, phần dư giữ lại. Khi lên thời:
  - roster đổi sang 5 lính + 1 siêu lính của thời mới; lính thời cũ đang trên sân vẫn đánh tiếp nhưng không gọi thêm được;
  - nhà đổi art và tên, `baseMaxHp` tăng, máu hiện tại giữ đúng tỷ lệ (500/1000 → 800/1600);
  - tầng đã xây giữ nguyên; súng/pháo cũ giữ nguyên, ô trống chỉ lắp được súng/pháo của thời mới;
  - kỹ năng thời đại đổi sang kỹ năng của thời mới; thời gian hồi đang chạy được giữ nguyên, như thời gian hồi triệu hồi.
- **Chặn tiến hóa** (`EvolveBlock`): chưa đủ XP · thời cuối · thời sau chưa thiết kế (`designed: false`) · không có dữ liệu. Hiện Thời 01–03 được thiết kế nên trận dừng ở Thời 03.
- **Kỹ năng thời đại** (`AbilitySystem`, `abilities.json`): khóa `eraAbilityUnlockSeconds` (30 giây) đầu trận, sau đó dùng theo cooldown. Không bao giờ trúng căn cứ hay quân mình.
  - `meteorShower` – Mưa Đá Núi Lửa (Thời 01): 12 tảng đá lửa trong 3 giây, một nửa nhắm thẳng lính địch, nửa còn lại rải ngẫu nhiên trên nửa sân địch; mỗi tảng 40 sát thương, bán kính 50.
  - `charge` – Đoàn Chiến Xa (Thời 02): 3 chiến xa ánh vàng (`ChargeRider`, dùng lại rig War Chariot) lao từ nhà mình sang; mỗi xe trúng mỗi lính địch một lần, 90 sát thương và hất lùi 60.
  - `falconDive` – Đàn Ưng Thép (Thời 03): 6 chim ưng thép lao từ trời xuống trong 1,2 giây, mỗi con nhắm một lính địch đứng đầu hàng (ít lính hơn thì vòng lại); mỗi cú 110 sát thương và choáng 1 giây. Không có lính địch thì chim lao xuống đất.
- **AI địch** (`EnemyCommander`, `ai_profiles.json`, mỗi stage chọn một profile): mỗi `aiDecisionInterval` giây lần lượt thử
  1. tiến hóa nếu đủ XP (ngưỡng nhân `aiEvolveXpMultiplier` của độ khó);
  2. dùng kỹ năng nếu có ít nhất `abilityMinThreats` lính người chơi trong `threatRange` tính từ nhà địch;
  3. gọi siêu lính với xác suất `superChance` khi đủ vàng;
  4. xây (lắp súng/pháo, đủ ô thì xây tầng) với xác suất `buildChance`;
  5. còn lại gọi lính thường, chọn theo `roleWeights` trong số lính đủ vàng.

  Có 4 profile: defensive, balanced, aggressive, rusher. Ba màn hiện có dùng balanced.
- **AI luôn lên đời trước người chơi** (`EvolutionBattleGame._keepAiAhead`, `aiEvolveLeadAt` trong difficulties.json): khi AI chưa ở thời cao hơn người chơi và thanh XP của người chơi đã đầy tới mốc của độ khó (Dễ 95%, Thường 85%, Khó 70%, Ác Mộng 50%), AI lên thời ngay, không cần XP của chính nó (XP của AI trừ ngưỡng, không âm). Nếu người chơi bấm Tiến hóa khi AI chưa dẫn trước (ví dụ nhận cả cục XP trong một frame), AI lên thời trước rồi người chơi mới lên. Luật này chỉ chạy khi có AI địch; AI vẫn tự tiến hóa sớm hơn bằng XP của nó như cũ.
- **HUD:** `EraPanel` (tên thời, thanh XP, nút Tiến hóa sáng khi đủ), `AbilityButton` (đếm ngược mở khóa / hồi chiêu), chip "Địch · Thời NN" cạnh nút tạm dừng, `EvolveBanner` (dải vàng khi người chơi lên thời, dải đỏ "Đối phương lên …" khi địch lên thời). Màn kết quả có thêm dòng thời đạt được.

## 7. Kỹ năng riêng của lính

Mỗi lính thường có 1 kỹ năng, siêu lính có 2, khai báo trong `assets/configs/skills.json` và gắn vào lính qua `units.json` `skillIds`. Màn Quân đội liệt kê tên kỹ năng (chạm để xem mô tả).

| Kiểu (`kind`) | Cách chạy | Kỹ năng đang dùng |
|---|---|---|
| `strike` | Đổi một đòn đánh: `trigger: every` mỗi đòn thứ N, `opening` đòn đầu tiên (nạp lại sau `rearmSeconds` không đánh nếu có). Có thể nhân sát thương, choáng, xuyên thêm mục tiêu, đánh lan, hất lùi (giới hạn cỡ lính), đốt, xuyên giáp (`armorPierce`, bỏ qua phòng thủ), đổi kiểu đạn; `killHaste` tăng tốc chạy sau mỗi lần hạ địch | Đập Đá, Lao Xuyên, Vồ Mồi, Dậm Đất, Tên Lửa, Xung Phong, Nhát Xẻ Giáp, Loạt Tên Cao, Cú Đâm Thương |
| `pulse` | Mỗi `interval` giây (và ngay khi xuất hiện nếu `onSpawn`), tác dụng lên đồng minh trong `radius`: hồi máu (kèm gỡ choáng/cháy nếu `cleanse`), khiên hút sát thương hoặc tăng sát thương; `target: all` hoặc `lowestHp` | Phúc Lành Tổ Tiên, Tiếng Gầm Cổ Đại, Khiên Ánh Dương, Chuông Thanh Tẩy |
| `lastStand` | Máu dưới `hpThreshold` thì giảm `damageReduction` sát thương nhận vào trong `duration`, rồi hồi `cooldown` | Tường Ngà |
| `formation` | Cộng `defensePerAlly` phòng thủ cho mỗi lính cùng loại đứng sát (khoảng hở thân ≤ `radius`), tối đa `maxBonus` | Đội Hình Khiên |
| `rangedBlock` | Chặn hẳn một đòn xa, rồi chờ `cooldown` | Tường Đồng |
| `beam` | Mỗi `interval` giây, nếu có lính địch trong `length` phía trước, bắn tia trúng mọi lính địch trên đường | Tia Mặt Trời |
| `resilience` | Bị động: `ccImmune` miễn choáng và hất lùi (kể cả của Đoàn Chiến Xa), `rangedDamageReduction` giảm đòn xa | Thân Đồng |
| `thorns` | Mỗi đòn cận chiến trúng lính này, kẻ đánh nhận lại `reflect` × máu thật sự mất, bỏ qua phòng thủ. Sát thương phản không kích hoạt gai của bên kia | Giáp Gai |
| `volley` | Mỗi `interval` giây bắn `count` phát vào các lính địch đầu hàng trong `range` phía trước, mỗi phát `damage` | Cung Thủ Trên Tháp |
| `siege` | Đòn đánh vào căn cứ nhân `baseDamageMultiplier` | Búa Phá Thành |

- **Dữ liệu và logic:** `StatusEffects` và `UnitSkills` là Dart thuần (domain); `SkillSystem` (engine) chạy đồng hồ, xung, tia; `CombatSystem` hỏi `SkillSystem.prepareAttack` khi lính bắt đầu đánh, `StrikeQueue` báo `onUnitHit` để áp choáng/đốt/hất lùi lên từng lính trúng đòn. `StrikeBonus` được dùng lại, không cấp phát mỗi đòn.
- **Đốt** gây sát thương chuẩn (bỏ qua phòng thủ) theo từng cụm 0,5 giây; lính chết vì cháy tính mạng hạ, vàng và XP cho phe châm lửa.
- **Không chồng:** hiệu ứng cùng loại lấy giá trị lớn hơn và làm mới thời gian; khiên giữ lớp lớn hơn.
- **Lính bị choáng** không phát xung hay bắn tia; kỹ năng bị động vẫn chạy.
- **Kỹ năng không bao giờ trúng căn cứ:** đòn đánh vào căn cứ là đòn thường, không tính vào bộ đếm đòn thứ N và không dùng mất đòn mở màn. Ngoại lệ: buff tăng sát thương (Tiếng Gầm) áp lên mọi đòn, và kỹ năng `siege` (Búa Phá Thành) chỉ tác dụng lên căn cứ.
- **Thứ tự khi một đòn trúng lính:** sát thương (qua phòng thủ, trừ khi xuyên giáp) → chặn / giảm / khiên của nạn nhân → `onUnitHit` báo về `SkillSystem.applyHit` với số máu thật mất: áp choáng, đốt, hất lùi nếu nạn nhân còn sống, rồi phản gai nếu là đòn cận chiến.
- **Hiển thị** (vẽ bằng hình đơn giản trên lính): sao vàng quay khi choáng, lửa khi cháy, bong bóng xanh khi có khiên, vòng cung ngà khi thế thủ, vầng dưới chân (vàng cam: tăng sát thương, xanh lá: tăng tốc, đồng: đội hình), vòng đồng khi chặn đòn xa; vòng sáng lan ra khi hồi máu / tạo khiên / gầm; tia vàng của Tia Mặt Trời.

## 8. Quy tắc

1. **Dữ liệu tách khỏi logic.** Chỉ số, kinh tế, công thức, giới hạn, animation đều nằm trong `assets/configs/`; vị trí xếp tầng nằm trong art.
2. **Không phụ thuộc cứng số realm, số thời, số lính, số súng/pháo.**
3. **Config sai thì dừng sớm**, liệt kê mọi lỗi (gồm bộ animation thiếu clip, windup vượt nhịp đánh, súng/pháo sai thời, kỹ năng thời đại, kỹ năng lính hoặc AI profile không tồn tại, tham số kỹ năng sai, `aiEvolveLeadAt` ngoài (0, 1], màn bắt đầu ở thời chưa thiết kế).
4. **Flame tự quản game loop.** Flutter chỉ gọi lệnh thô; HUD đọc notifier chỉ báo khi giá trị đổi.
5. **Không cấp phát mỗi frame** trong render và vòng chiến đấu.
6. **AI tách khỏi hiển thị.** `UnitBrain`, `EnemyCommander`, `StrikeQueue`, `AbilitySystem`, `SkillSystem` không phụ thuộc vào việc vẽ; không có art thì lính/nhà/súng hiện khối thay thế và logic vẫn chạy (test dùng `loadArt: false`).
7. **Component không tải bất đồng bộ thì `onLoad` đồng bộ.**
8. **Màn hình không gọi GetIt**; `AppRouter` truyền phụ thuộc.
9. **Chữ hiển thị nằm trong `AppStrings`**; **UI co giãn theo `context.uiScale`**.

## 9. Build và kiểm thử

```powershell
flutter analyze
flutter test
python tools/build_art.py
```

Build Android cần JDK 17 trở lên; máy dev đang có Java 8 trên PATH nên dùng JDK của Android Studio:

```powershell
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"; flutter build apk --debug
```

Test (151):

| Nhóm | Nội dung |
|---|---|
| `test/data/config/` | Nạp config thật; config sai bị bắt kèm thông báo rõ (gồm kỹ năng thời đại / kỹ năng lính lạ, đòn mỗi N thiếu N, mốc AI dẫn trước sai, thiếu AI profile) |
| `test/features/battle/domain/` | Sát thương, ví vàng, kinh tế + XP, luật triệu hồi, chỉ số theo độ khó, PrepareBattle, EraProgression, StatusEffects (choáng, đốt, chặn, giảm sát thương, khiên, buff), UnitSkills (đòn thứ N, đòn mở màn) |
| `test/features/battle/engine/unit_brain_test.dart` | State machine của lính, choáng, tăng tốc |
| `test/features/battle/engine/rig_animator_test.dart` | Keyframe (mượt qua khoá, nối vòng lặp, alpha không vượt), kế thừa bộ animation, đi/đánh/trúng đòn, tốc độ clip, hoà clip, bắt đầu giữa clip, co giãn quanh bàn chân |
| `test/features/battle/engine/turrets_and_strikes_test.dart` | Vung tay trước khi trúng, hủy đòn khi người đánh chết, xây tầng, lắp/bán súng/pháo, tầm bắn, nổ lan, xuyên, tia nóng dần, AI địch tự xây |
| `test/features/battle/engine/evolution_battle_game_test.dart` | Camera, triệu hồi, thu nhập, giao tranh, xếp hàng, thắng, thua, AI ra quân |
| `test/features/battle/engine/evolution_and_abilities_test.dart` | XP từ hạ lính và đánh nhà, tiến hóa (roster, súng/pháo, nhà, máu, kỹ năng), chặn ở thời chưa thiết kế, khóa/hồi kỹ năng, Mưa Đá Núi Lửa, Đoàn Chiến Xa, AI tiến hóa và dùng kỹ năng, AI luôn lên đời trước người chơi |
| `test/features/battle/engine/unit_skills_test.dart` | Từng kỹ năng của 18 lính (Thời 01–03) trong trận thật, và mạng hạ do cháy |
| `test/features/battle/presentation/` | Màn kết quả |
| `test/app/app_navigation_test.dart` | Menu → Quân đội (kèm tên kỹ năng) → Cài đặt → Chọn màn → Trận (HUD, XP, nút Tiến hóa, thời của địch, bảng Xây dựng, tạm dừng, thoát) |

## 10. Việc tiếp theo

- Thiết kế và dựng Thời 04–07 để trận đi hết 7 thời; khi đó bỏ các màn thử Thời 02 và 03.
- Cân bằng: thời gian lên thời, sức mạnh kỹ năng thời đại và kỹ năng lính, mốc AI dẫn trước, độ khó AI theo profile.
- Hiệu ứng kỹ năng hiện là hình vẽ đơn giản; giai đoạn hoàn thiện thay bằng hiệu ứng đẹp hơn và âm thanh.
- Giai đoạn 4 (xem `docs/design/game_design.md`).
