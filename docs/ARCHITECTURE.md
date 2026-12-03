# Project Evolution – Kiến trúc

Cập nhật: 2026-11-28 · Hạ Giới đủ 7 thời: trận chính đi trọn Thời 01 → 07, chế độ Thử Thời, bản đồ khu vực dạng đảo nổi, cân bằng trọn trận 7 thời · Giai đoạn 3 – Vòng tiến hóa (XP, tiến hóa trong trận, kỹ năng thời đại, kỹ năng riêng của lính, AI theo profile luôn lên đời trước người chơi). Thiết kế game xem `docs/design/game_design.md`.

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
├── data/preferences/             UiPreferences: lựa chọn giao diện lưu trên máy (shared_preferences)
├── features/
│   ├── home/presentation/        Main Menu (Trận đấu, Thử thời, Quân đội, Cài đặt)
│   ├── realm/presentation/       Bản đồ đảo nổi (RealmSelectScreen, realm_map_painters), danh sách Thử Thời (TrialSelectScreen)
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
│       │   ├── effects/          ProjectileEffect (25 kiểu đạn, gồm thiên thạch, tên lửa, sóng chuông, chim ưng, đạn chì, đạn đại bác, bom, đạn lựu pháo, lửa, rốc-két, lựu đạn choáng, laser, plasma, đạn ray), ImpactEffect (cả quầng tím của vũ khí năng lượng),
│       │   │                     SkillRingEffect, BeamFlashEffect, SmokePuffEffect (khói đầu nòng), SteamBlastEffect, MineEffect,
│       │   │                     SmokeMarkerEffect, SmokeScreenEffect, FlashBurstEffect, TransportPlaneEffect,
│       │   │                     LightningEffect, OrbitalBeamEffect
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
tools/build_art.py                sinh toàn bộ atlas + rig từ concept SVG, và ảnh nguyên khối cho world art (đảo nổi)
docs/design/                      thiết kế game và concept SVG (nguồn của art)
docs/screenshots/                 ảnh chụp kiểm tra trên máy ảo
```

## 3. Luồng dữ liệu

```text
assets/configs/*.json → GameConfigRepository (parse + validate) → GameCatalog
                                                                     │
Khu vực (trận chính) / Thử Thời → PrepareBattle(stageId, difficultyId) ┘
        │  BattleSetup (stage, thời xuất phát hai phe, vàng khởi đầu, EraContent của mọi thời đã thiết kế,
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
   │                                 │  6. AbilitySystem: thiên thạch rơi, chiến xa lao qua, chim ưng lao xuống, đạn hạm đội, mìn chờ dưới đất
   │                                 │  7. StrikeQueue: vung tay → (đạn bay) → trúng → sát thương → choáng/đốt/hất lùi → vàng + XP
   │                                 │  8. AI dẫn trước: địch chưa vượt thời người chơi mà thanh XP người chơi đủ đầy → địch lên thời
   │                                 │  9. kiểm tra căn cứ → BattleSummary; ghi BattleHudModel
   ├── BattleHud ◄── ValueListenable (vàng, nút triệu hồi, thời + XP, kỹ năng, thời của địch)
   │      └── nút Tiến hóa → game.evolve(player); nút kỹ năng → game.useAbility(player)
   ├── BuildPanel ◄── baseRevision + vàng; gọi game.buildFloor / buildTurret / sellTurret
   └── BattleCubit ◄── onBattleEnded → Thắng/Thua; pause/resume → pauseEngine/resumeEngine
```

### Chế độ chơi và khu vực

- **Menu chính** có hai chế độ: **Trận đấu** và **Thử thời**. Cả hai mở **bản đồ khu vực** (`RealmSelectScreen`), có mọi realm trong `realms.json`.
- **Bản đồ đảo nổi:**
  - Mỗi realm là một hòn đảo nổi trong cùng một bầu trời. Ảnh đảo là `assets/images/world/island_<theme>.png` (`ArtPaths.realmIsland`), vẽ từ `docs/design/world/art/` (xem `docs/design/world/realm_map.md`).
  - Độ cao theo `theme`: Thiên Giới trên cao, Hạ Giới ở giữa, Địa Ngục ở thấp. Thứ tự trái → phải theo `order`, nối bằng một đường chấm (`RealmRoutePainter`).
  - Bầu trời (`RealmSkyPainter`) chuyển từ ánh vàng thiên đường ở trên xuống hoàng hôn đỏ của vực sâu ở dưới, có tia nắng, mây trôi, biển mây và hạt sáng bay lên.
  - Mỗi đảo nhấp nhô, có quầng sáng và đá trôi bên cạnh. Hiệu ứng riêng (`IslandFxPainter`): chim bay quanh Hạ Giới, sao lấp lánh quanh Thiên Giới, tàn lửa bốc lên từ Địa Ngục.
  - Chạm vào đảo hoặc bảng tên để chọn: đảo được chọn to lên và sáng hơn. Bảng bên trái hiện tên, trạng thái, mô tả `description` và nút vào.
  - Chỉ thân đảo nhận chạm (vùng bầu dục `_BodyClipper`), nên khung ảnh chồng nhau không giành chạm của đảo bên cạnh.
  - Kích thước đảo tự co theo màn: rộng hơn khi màn đủ cao để các đảo không chồng nhau, hẹp lại trên điện thoại.
  - Giảm chuyển động (accessibility) thì mọi thứ đứng yên.
  - Realm chưa `playable` hoặc chưa có trận chính thì đảo bị giảm màu, có ổ khóa, bảng tên có khóa và nút "Sắp ra mắt" (`GameCatalog.canPlay`).
  - Hạ Giới và Địa Ngục mở đủ 7 thời. Thiên Giới chưa có thời nào. Khi một realm `playable` còn thời `designed: false`, bảng bên trái ghi "Đã mở N/7 thời, các thời sau sắp ra mắt" (`AppStrings.matchPartial`) và trong trận nút Tiến hóa báo "Thời sau chưa mở".
- **Trận đấu:** vào thẳng **trận chính** của realm, tức stage `mode: match` (`GameCatalog.matchOf`).
  - Cả hai phe bắt đầu ở Thời 01 và tiến hóa qua đủ các thời tới thời cuối trong cùng một trận.
  - Hạ Giới dùng `mortal_match` "Hành Trình Bảy Thời", chiến trường dài 2.800.
  - Địa Ngục dùng `infernal_match` "Bóng Lửa Bảy Thời" (2.800) và 7 thử thời: `infernal_stage01` "Hầm Lưu Huỳnh", `infernal_stage_era02_trial` "Bến Vong Xuyên", rồi `infernal_stage_era03_trial` … `era07_trial` ("Điện Thứ Mười", "Bến Biển Lửa", "Xưởng Luyện Hồn", "Trại Giam Thép", "Bờ Vực Hư Không"; vàng khởi đầu và chiều dài như thử thời Hạ Giới cùng thời). Thiết kế: `docs/design/infernal_realm/`.
  - Từ Thời 03, quân, súng/pháo và kỹ năng thời đại của Địa Ngục có đúng chỉ số của thời Hạ Giới cùng số (giá, máu, sát thương, tầm, KN), chỉ đổi tên, hình, kiểu đạn và vài nét kỹ năng (Thương Câu Hồn hút hồn 30%, Đạn Lưu Huỳnh làm bỏng, lửa ma, bom dung nham), để trận chính Địa Ngục giữ nhịp đã cân của Hạ Giới.
  - Trận nạp art của mọi thời đi tới được ngay lúc mở. Với 7 thời, trên máy ảo mất khoảng 1 giây.
- **Thử thời:** chọn realm rồi chọn một trong các stage `mode: trial` (`TrialSelectScreen`, `GameCatalog.trialsOf`).
  - Mỗi stage bắt đầu thẳng ở một thời, có vàng khởi đầu riêng, và vẫn tiến hóa tiếp được.
  - Thẻ hiện tên thời, tên màn, mô tả và ảnh 6 quân của thời.
- **Validator:**
  - Mỗi realm `playable` phải có đúng một trận chính.
  - Trận chính phải cho cả hai phe bắt đầu ở thời 1.

## 4. Animation (cutout)

- **Nguồn:** mỗi concept SVG chia thành các bộ phận `<g data-part data-pivot data-parent>` (tay, chân, thân, đầu, vũ khí…). Pivot là khớp xoay; parent tạo chuỗi khớp (vũ khí theo tay, tay theo thân).
- **Build:** `python tools/build_art.py` mở một trang trong Chrome headless, vẽ từng bộ phận riêng lên canvas, cắt sát viền, xếp vào một atlas cho mỗi màu phe, ghi `.rig.json` (thứ tự vẽ, pivot, parent, vị trí trong atlas). Kèm ảnh chân dung cho HUD. Khoảng 2 giây cho toàn bộ art.
- **Clip:** `assets/configs/animations.json`, mỗi bộ (biped_swing, biped_throw, biped_thrust, biped_bow, biped_cast, biped_shield, biped_musket, biped_drum, quadruped, chariot, cavalry, cavalry_gun, mammoth, colossus, siege, bombard, ironclad, turret_swing/recoil/tilt) gồm idle, walk, attack, hurt, death. Keyframe xoay, dời, co giãn (`scaleX`, `scaleY`, quanh khớp; root co giãn quanh bàn chân) và alpha theo thời gian chuẩn hóa 0..1. Bộ con kế thừa bộ cha (`extends`).
- **Đường cong:** mặc định `smooth` (Catmull-Rom): chuyển động chảy qua các khoá chứ không dừng ở từng khoá; clip lặp nối mượt qua điểm cuối/đầu; clip một lần vẫn bắt đầu và kết thúc ở trạng thái nghỉ. Độ dốc tại mỗi khoá được giới hạn (đứng yên ở đỉnh, đáy và mép đoạn giữ nguyên; không quá 3 lần độ dốc bên cạnh) nên đường cong không bao giờ vượt quá giá trị khoá, ví dụ chân không dài ra khi đang chạm đất. `ease` dừng ở mỗi khoá như kiểu cũ, `linear` cho bánh xe. Alpha luôn đi khoá-tới-khoá, không vượt 0..1.
- **Squash & stretch:** thở khi đứng (nở 2%), nhún theo bước chân, gồng trước đòn (bẹp xuống) rồi vươn ra đúng lúc trúng, bị đánh thì bẹp ngang và giật lùi, chết thì nảy nhẹ rồi nằm im. Đơn vị lớn (ma mút, khổng tượng, xe, ngựa, tháp công thành) co giãn một nửa. Bệ súng/pháo nhún khi bắn.
- **Chạy:** `RigAnimator` giữ tư thế trong mảng số dùng lại mỗi frame, áp root → chuỗi cha → con rồi `drawImageRect` từng bộ phận. Không cấp phát trong vòng vẽ ngoài `Color` cho độ trong suốt.
- **Chuyển động thứ cấp** (`secondary` trong animations.json, `RigAnimator._addLife`): lớp tự sinh chồng lên mọi clip để nhân vật không cứng như một khối:
  - **Lò xo theo bộ phận:** đầu, tóc, áo choàng, đuôi, vòi, cổ ngựa, dây cương, tay sau, trống, cờ, ống khói, khăn quàng, túi thuốc. Mỗi bộ phận có một lò xo tắt dần (`frequency`, `damping`): khi bộ phận cha xoay nhanh thì nó trễ lại rồi bắt kịp (`follow`), khi cả người tăng/giảm tốc, lao tới khi đánh hoặc bị hất lùi thì nó ngả theo quán tính (`sway`), không vượt `max` độ. Bộ phận cha được tính trước con nên tóc trễ theo đầu, đầu trễ theo thân.
  - **Dồn trọng tâm:** khi đứng hoặc đi, bộ phận `body` lắc rất chậm (tối đa `sway` độ, chu kỳ khoảng `swayPeriod` giây), mỗi lính một pha (`seed` lấy từ lính) nên cả hàng không đung đưa đồng loạt.
  - **Co gối:** clip đi của người, ngựa, thú co ngắn chân (`scaleY` 0,86–0,92) ở giữa pha nhấc chân, nên bàn chân nhấc lên thay vì quét đất.
  - `UnitComponent` báo cho animator quãng đường lính vừa đi mỗi frame (`travel`, âm khi bị đẩy lùi). Ảnh chụp hoà clip bỏ phần chuyển động thứ cấp ra để không cộng hai lần. Validator chặn tham số lò xo sai.
- **Chuyển clip mượt:** đổi clip (đứng ↔ đi ↔ đánh ↔ chết) thì hoà từ tư thế đang thấy sang clip mới trong 0,16 giây (đòn đánh 0,06 giây để vẫn trúng đúng lúc, súng/pháo 0,04 giây). Mỗi lính thở theo nhịp riêng (lệch pha và nhanh/chậm ±10%) nên cả đội không nhún cùng lúc.
- **Hiệu ứng lính:** xuất hiện thì nảy lên từ chân (hơi vượt 1 rồi về) kèm vòng bụi; trúng đòn chớp trắng rồi mờ dần qua 3 nấc; chết mờ dần trong 0,6 giây.
- **Đồng bộ:** clip đi được tăng/giảm tốc theo `stride` để chân khớp tốc độ di chuyển; clip đánh được kéo giãn để khung `impact` trùng đúng `attackWindup` của lính — lúc đó `StrikeQueue` mới gây sát thương hoặc thả đạn. Trúng đòn chồng clip hurt + chớp trắng; chết phát clip death rồi mờ dần.
- **Bộ phận ẩn khi nghỉ:** bộ phận có `data-rest-alpha="0"` trong SVG (chớp lửa đầu nòng) được ghi `restAlpha` vào rig, ẩn ở mọi clip và chỉ hiện khi clip khoá alpha cho nó (đúng khung bắn).
- **Đổi art:** sửa SVG → chạy lại `build_art.py`. Code không cần đổi nếu giữ tên bộ phận. Chỉ build một phần: `python tools/build_art.py era07 world` (tên thư mục) hoặc `python tools/build_art.py infernal_era01` (mã thời), hoặc một file: `python tools/build_art.py infernal_era02:bone_spearman`. Mỗi lần chạy dùng một profile Chrome riêng, nên build nhiều file khác nhau cùng lúc được. Art của mỗi realm nằm ở `docs/design/<realm>/art/eraNN/` và ra `assets/images/{units,turrets,bases}/<realm>_eraNN/` (bảng `ERAS` trong `build_art.py`).
- **World art** (`docs/design/world/art/`): không chia bộ phận, không màu phe; mỗi SVG thành một ảnh nguyên khung `assets/images/world/<tên>.png`, không cắt viền để các đảo cùng khung 1000×800.

## 4b. Nền động

- **Chiến trường** (`BattlefieldBackground`): trời và mặt trời có quầng thở, tia nắng xoay chậm; mây trôi theo gió; cảnh xa của từng thời; ba lớp đồi; cây đung đưa trên đồi gần; mặt đất có sỏi và cỏ ngả theo gió (có cơn gió quét qua); thỉnh thoảng có đàn chim bay ngang; hạt bay trong không khí. Chỉ vẽ phần đang thấy trên màn hình.
- **Parallax:** mỗi lớp đi theo một phần chuyển động của camera (mây 12%, cảnh xa 22%, đồi xa 38%, đồi giữa 58%, đồi gần và cây 80%, mặt đất 100%), nên kéo chiến trường thấy có chiều sâu.
- **Theo thời:** `eras.json` có `backdrop` cho mỗi thời: `volcano` (Thời 01: núi lửa bốc khói, miệng dung nham sáng nhịp, than hồng bay lên), `sunTemple` (Thời 02: kim tự tháp bậc và tháp đá, chóp vàng loé nắng, bụi vàng), `castle` (Thời 03: lâu đài có cờ bay, không khí mát, phấn hoa trắng), `harbor` (Thời 04: biển sau đồi lấp lánh, tàu buồm trôi, hải đăng có chùm sáng quét, khói súng mỏng), `foundry` (Thời 05: nhà máy mái răng cưa, ống khói nhả khói cuồn cuộn, cửa sổ lò sáng nhấp nháy, đoàn tàu hơi nước chạy trên cầu cạn, muội than bay), `city` (Thời 06: hai lớp nhà cao tầng mờ khói bụi, cửa sổ sáng lấp lánh, đèn đỏ hàng không nhấp nháy trên nóc, tháp truyền hình, phản lực kéo vệt khói qua trời, bụi bê tông bay), `future` (Thời 07: tháp mảnh có dải đèn tím, hai làn xe bay trôi ngược chiều, thang máy vũ trụ có trạm vòng và buồng leo, hạt năng lượng tím bay lên), `brimstone` (Địa Ngục: trời đỏ thẫm khói lưu huỳnh, núi lửa và vách đá đen, sông dung nham chảy dưới chân đồi, đất tro và cỏ cháy, tàn lửa bay; `BackdropTheme` có thêm màu đất, cỏ, thân cây, mây riêng), `judgmentHalls`, `fireSea`, `soulFoundry`, `steelPrison`, `voidAbyss` (Địa Ngục Thời 03–07: vẽ lại hình của `castle`, `harbor`, `foundry`, `city`, `future` bằng màu Âm Phủ, qua `BackdropStyle.shape`: điện đen dưới trời đỏ sẫm, biển dung nham có thuyền ma, lò luyện khói tím, tháp ngục thép trong khói lưu huỳnh, tháp đá đen vân tím dưới trời hư không), `netherRiver` (Địa Ngục Thời 02: trời tím đen chuyển hồng tro, sông Vong Xuyên màu oải hương có đốm hồn trôi, cầu đá Nại Hà vòng cung có đèn lồng, cổng tam quan mái cong, hạt hồn ma bay lên), `plains` cho thời chưa thiết kế. `BackdropTheme` giữ màu trời, đồi, cây, hạt cho từng kiểu. Khi người chơi lên thời, nền chuyển dần sang cảnh mới trong 2,4 giây.
- **Menu** (`GameBackdrop`): tia nắng xoay, mây trôi, đàn chim, đồi trôi rất chậm, cỏ lay, bụi bay. Đứng yên khi hệ điều hành bật giảm chuyển động (test điều hướng bật chế độ này để `pumpAndSettle` dừng được).

## 5. Cơ chế chiến đấu

- **Một làn.** Mọi lính và súng/pháo nhắm vào lính đầu hàng đối phương; lính hết đối thủ thì đánh căn cứ. Súng/pháo không bắn căn cứ.
- **Xếp hàng.** Lính dừng sau đồng đội phía trước (`CombatSystem.spacing`); lính đánh xa bắn qua đầu đồng đội. Riêng siêu lính không chặn đồng đội: lính nhỏ đi lọt qua chân nó lên trước, nên một gã khổng lồ đánh chậm ở đầu hàng không bắt cả đạo quân (và lính đánh xa) đứng chờ ngoài tầm. Đứng sau lính khác thì siêu lính vẫn xếp hàng như thường.
- **State machine** (`UnitBrain`): idle · findTarget · move · attack · stunned · dead. Lính bị choáng đứng yên, không đánh, đồng hồ đánh cũng dừng.
- **Nhịp đòn** (`StrikeQueue`): kích hoạt → vung tay (`attackWindup`) → thả đạn (lính đánh xa, súng/pháo) → bay → trúng. Người đánh chết trước khi thả thì đòn bị hủy; mục tiêu chết trước thì đòn trượt. Đối tượng trong hàng đợi được dùng lại (pool).
- **Kiểu sát thương súng/pháo:** single, splash (mọi lính trong bán kính điểm nổ), pierce (mục tiêu + lính ngay sau trong 140 đơn vị), beam (sát thương liên tục mỗi 0,2 giây, nóng dần khi giữ cùng mục tiêu), salvo (`salvoCount` phát cùng lúc, mỗi phát một lính địch từ đầu hàng về sau, nổ lan), chain (sét đánh ngay mục tiêu rồi nhảy tối đa `chainCount` lần sang lính địch gần nhất chưa bị đánh trong `chainRange`, mỗi lần giữ `chainFalloff` sát thương; vẽ bằng `LightningEffect`). `armorPierce` cho súng/pháo bỏ qua phòng thủ. Tia có đạn năng lượng (`laser`) vẽ màu tím.
- **Sát thương:** `attack × K / (K + defense)`, tối thiểu `minimumDamage`. K là `defenseScaling` của **thời của lính bị đánh** (eras.json: 50 · 80 · 128 · 205 · 328 · 524 · 839, mỗi thời ×1,6 như máu nhà), lấy qua `CombatStats.defenseScaling`. Vì phòng thủ trong config tăng theo thời, K tăng cùng nhịp giữ cho phòng thủ có cùng sức nặng ở mọi thời: lính cận chiến cùng thời luôn chặn khoảng 15% đòn, xe tăng khoảng 26–31%; vũ khí thời cũ vẫn gần như không xước giáp thời mới vì sát thương nhỏ hơn hẳn. Trước đây K cố định 50 nên Thời 07 chặn tới 75–86%, trận cuối giằng co mãi. Sau đó lính nhận đòn trừ tiếp theo kỹ năng: chặn đòn xa → giảm sát thương đòn xa → thế thủ → khiên hút (xem mục 7). Đòn có đạn (lính đánh xa, súng/pháo, thiên thạch, tia) tính là đòn xa.
- **Nhà nhiều tầng** (`BaseComponent`, `BaseBuildSystem`): tầng trệt có sẵn; tầng 2, 3 giá `turretSlotCosts`. Vị trí xếp tầng và chỗ đứng của súng/pháo đọc từ `data-stack-top`, `data-stack-x`, `data-turret-anchor` trong SVG; phe địch lật gương.
- **Thu nhập thụ động:** mỗi phe nhận `passiveGoldPerSecond` của **thời nó đang ở** (eras.json: 3 · 7 · 12 · 20 · 34 · 55 · 89 vàng/giây, tăng cùng nhịp giá lính, khoảng một lính cận chiến mỗi 17 giây ở mọi thời), nhân `aiIncomeMultiplier` với AI. Trước đây cố định 3 vàng/giây nên các thời sau thiếu vàng: một lính Thời 07 tốn 8 phút thu nhập.
- **Vàng khởi đầu:** `battle_rules.json` `startingGold` (175); màn bắt đầu ở thời sau ghi đè bằng `startingGold` của stage (màn thử Thời 02–07: 420/700/1.200/2.000/3.200/5.200, khoảng 3,5 lính rẻ nhất của thời đó như ở Thời 01). Hai phe như nhau.
- **Súng đạn:** mỗi phát của kiểu đạn thuốc súng (đạn chì, đạn đại bác, bom, đạn lựu pháo) để lại một cụm khói ở đầu nòng; đạn đại bác, bom và đạn lựu pháo nổ bằng quầng lửa. Súng/pháo kiểu tia có `projectile: flame` (Súng Phun Lửa) vẽ một luồng lửa rung rinh, nở rộng về phía mục tiêu thay cho tia sáng vàng. Đạn Địa Ngục: `fireball` (cầu lửa bay thẳng, nổ quầng lửa), `lavaBomb` (cục đá dung nham nứt sáng, bay vòng cung cao, nổ quầng lửa), `soulfire` (đốm lửa ma màu oải hương, tính là đạn năng lượng), `skull` (sọ cháy lửa ma, bay vòng cung cao, nổ quầng tím), `chain` (đoạn xích sắt có cùm, sáng màu hồn ma, rơi chéo từ trời như chim ưng). Súng/pháo kiểu tia có `projectile: soulfire` (Đèn Hồn) chiếu một luồng sáng ma hình nón, rung rinh, có hồn trôi dọc theo.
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
- **Chặn tiến hóa** (`EvolveBlock`): chưa đủ XP · thời cuối · thời sau chưa thiết kế (`designed: false`) · không có dữ liệu. Hạ Giới đã thiết kế đủ 7 thời, trận dừng ở thời cuối (Thời 07, `xpToEvolve: null`): nút Tiến hóa hiện "Thời cuối".
- **Kỹ năng thời đại** (`AbilitySystem`, `abilities.json`): khóa `eraAbilityUnlockSeconds` (30 giây) đầu trận, sau đó dùng theo cooldown. Không bao giờ trúng căn cứ hay quân mình.
  - **Tốn kinh nghiệm:** mỗi lần dùng trừ `xpCost` KN khỏi thanh XP đang tích để lên thời sau (khoảng 20% `xpToEvolve` của thời: 200 / 500 / 1.000 / 1.800 / 3.000 / 4.800 / 7.600 KN cho Thời 01–07; ở thời cuối KN vẫn tích từ hạ lính và đánh nhà, chỉ để dùng kỹ năng). Thiếu KN thì bị chặn (`AbilityBlock.notEnoughXp`), không mất gì. AI trả cùng luật, nhân `aiEvolveXpMultiplier` của độ khó như ngưỡng tiến hóa của nó (`BattleSideState.abilityXpCost`). Nút kỹ năng có nhãn giá KN, chuyển đỏ khi thanh XP chưa đủ. Validator chặn `xpCost` âm hoặc từ một thanh XP của thời trở lên.
  - `meteorShower` – Mưa Đá Núi Lửa (Thời 01): 18 tảng đá lửa trong 4,5 giây, một nửa nhắm thẳng lính địch, nửa còn lại rải ngẫu nhiên trên nửa sân địch; mỗi tảng 60 sát thương, bán kính 50.
  - `charge` – Đoàn Chiến Xa (Thời 02): 4 chiến xa ánh vàng (`ChargeRider`, dùng lại rig War Chariot) lao từ nhà mình sang; mỗi xe trúng mỗi lính địch một lần, 120 sát thương và hất lùi 60.
  - `falconDive` – Đàn Ưng Thép (Thời 03): 12 chim ưng thép lao từ trời xuống trong 2 giây, mỗi con nhắm một lính địch đứng đầu hàng (ít lính hơn thì vòng lại); mỗi cú 340 sát thương và choáng 1 giây. Không có lính địch thì chim lao xuống đất.
  - `broadside` – Hạm Đội Pháo Kích (Thời 04): 10 quả đạn đại bác bắn từ ngoài khơi trong 2,5 giây, rơi thành dải dài `length` (640) bắt đầu từ lính địch đầu hàng lùi dần về phía nhà địch (không có lính thì bắt đầu cách nhà mình 420); mỗi quả 250 sát thương, nổ lan 70, hất lùi 30.
  - `minefield` – Trận Địa Mìn (Thời 05): 8 quả mìn rơi lần lượt thành dải dài `length` (600) từ lính địch đầu hàng lùi về phía nhà địch. Mìn chạm đất 0,6 giây thì sẵn sàng; lính địch nào đứng trong thân mình + 6 đơn vị quanh quả mìn thì mìn nổ (520 sát thương, nổ lan 80, hất lùi 40, nên có thể đẩy địch sang quả kế tiếp). Mìn không ai giẫm thì tắt sau `duration` (45 giây). Lính đang bay (trực thăng, lính dù chưa chạm đất) không làm mìn nổ.
  - `airdrop` – Đổ Bộ Đường Không (Thời 06): một máy bay vận tải (`TransportPlaneEffect`, tốc độ `speed`) bay ngang từ phía phe dùng và thả `count` (6) lính `unitId` (Lính Súng Máy, tổng 7.080 vàng) bằng dù, mỗi lính đúng lúc máy bay qua chỗ đáp. Chỗ đáp là một hàng cách nhau 56 ngay sau lính đi đầu của phe mình (chưa có lính thì cách cổng 30% chiến trường), không vượt lính địch đi đầu và không lùi quá cổng nhà. Lính dù là lính thật (`SummonSystem.deploy`): không tốn vàng, không tính là lính đã gọi, lơ lửng 2 giây dưới dù màu phe (`UnitComponent.landing`: chưa đi, chưa đánh) rồi chạm đất tung bụi. Mỗi lính chỉ đáp khi quân còn chỗ; quân đã đủ số thì kỹ năng bị chặn (`AbilityBlock.armyFull`) và không mất KN. Validator đòi `unitId` là lính thường cùng thời và `speed` dương.
  - `orbitalBeam` – Pháo Quỹ Đạo (Thời 07): một cột sáng tím (`OrbitalBeamEffect`) từ trời rơi xuống lính địch đi đầu (chưa có thì giữa chiến trường) và quét `length` (640) về phía nhà địch trong `duration` (5,5 giây). Cứ mỗi 0,25 giây, mọi lính địch trong `radius` (90) + thân mình quanh cột sáng nhận `damage` × 0,25 (2.400 sát thương/giây, tính là đòn xa). Không trúng căn cứ.
  - `eruption` – Mạch Dung Nham Phun Trào (Địa Ngục Thời 01): đất nứt và phun `count` (8) cột dung nham (`GeyserEffect`) lần lượt trong `duration` (2,5 giây), thành dải dài `length` (520) từ lính địch đầu hàng lùi về phía nhà địch (không có lính thì từ giữa chiến trường). Mỗi cột trồi lên 0,35 giây rồi nổ: 65 sát thương, nổ lan `radius` (65), hất lùi `knockback` (20) và làm bỏng `burnDps` (6/giây) trong `burnSeconds` (3 giây). Validator đòi bán kính và độ dài dương, hất lùi không âm, và bỏng có cả sát thương lẫn thời gian (hoặc không có cả hai).
  - Kỹ năng thời đại có thể đổi kiểu đạn bằng `projectile`: Xích Phán Quyết (Địa Ngục Thời 03) là `falconDive` với `projectile: chain`; Pháo Kích Thuyền Ma (Thời 04) là `broadside` với `lavaBomb`; Bẫy Xích Hồn (Thời 05) là `minefield` với `chain`, mìn được vẽ thành bẫy xích có quầng tím (`MineEffect.snare`). Đổ Bộ Quỷ Dơi (Thời 06) là `airdrop` thả Quỷ Súng Máy.
  - `singularity` – Hố Đen Vực Thẳm (Địa Ngục Thời 07): chạy như `orbitalBeam` (cùng số: quét 640 trong 5,5 giây, bán kính 90, 2.400 sát thương/giây) nhưng vẽ thành hố đen xoáy tím có hạt bị hút vào (`SingularityEffect`).
  - `tide` – Sóng Vong Xuyên (Địa Ngục Thời 02): `count` (2) con sóng nước ma (`TideWave`, vẽ bằng code) lần lượt cuốn từ nhà mình sang nhà địch với tốc độ `speed` (900), cách nhau `duration` / `count` giây (2 giây). Mỗi con sóng trúng mỗi lính địch một lần: 260 sát thương, đẩy lùi `knockback` (50) và choáng `stunSeconds` (0,8 giây). Dùng chung đường quét với Đoàn Chiến Xa (`AbilitySystem._sweep`). Hai sóng cách nhau đủ lâu để xương binh vừa ráp xương xong bị sóng sau đánh tiếp. Validator đòi tốc độ dương, ít nhất 1 sóng, hất lùi và choáng không âm.
  - **Kỹ năng của AI** mạnh theo độ khó như lính của nó: sát thương nhân `enemyDamageMultiplier` (Dễ 0,8 · Thường 1 · Khó 1,25 · Ác Mộng 1,6; `AbilitySystem.enemyDamageMultiplier`). Lính dù của AI nhận máu và sát thương theo độ khó như lính được gọi.
  - **Giá trị nhận lại so với KN bỏ ra** (báo cáo `ability_potency_test.dart`): bắn vào một hàng 6 lính (2 cận chiến, 1 tốc độ, 2 đánh xa, 1 xe tăng). KN hoàn lại là KN từ những lính bị hạ (2 × giá).

    | Kỹ năng | Hàng cùng thời: hạ · máu hàng mất · KN hoàn lại | Hàng hơn một thời: hạ · máu mất · KN hoàn lại |
    |---|---|---|
    | Mưa Đá Núi Lửa | 4/6 · 67% · 280% | 3/6 · 47% · 540% |
    | Đoàn Chiến Xa | 5/6 · 72% · 312% | 2/6 · 60% · 208% |
    | Đàn Ưng Thép | 5/6 · 70% · 256% | 2/6 · 53% · 176% |
    | Hạm Đội Pháo Kích | 4/6 · 73% · 202% | 2/6 · 54% · 160% |
    | Trận Địa Mìn | 5/6 · 70% · 236% | 3/6 · 60% · 219% |
    | Đổ Bộ Đường Không | thả 6 lính trị giá 7.080 vàng cho 4.800 KN | |
    | Pháo Quỹ Đạo | 4/6 · 67% · 206% | (thời cuối) |
    | Mạch Dung Nham Phun Trào (Địa Ngục) | 5/6 · 70% · 330% | 2/6 · 59% · 320% |
    | Sóng Vong Xuyên (Địa Ngục) | 5/6 · 73% · 312% | 2/6 · 64% · 208% |
    | Địa Ngục Thời 03–07 | giống hệt kỹ năng Hạ Giới cùng thời | |

    Trước lượt chỉnh này, kỹ năng chỉ hạ được 2 lính đánh xa của hàng cùng thời (hoàn lại khoảng 100% KN). Gặp hàng hơn một thời (AI thường đi trước một thời), kỹ năng Thời 03–05 không hạ được ai và hoàn lại 0%. Lần chỉnh trước đó, Pháo Quỹ Đạo còn gây 0% máu vì tia bị Lá Chắn Năng Lượng hút hết.
- **AI địch** (`EnemyCommander`, `ai_profiles.json`, mỗi stage chọn một profile): mỗi `aiDecisionInterval` giây lần lượt thử
  1. tiến hóa nếu đủ XP (ngưỡng nhân `aiEvolveXpMultiplier` của độ khó);
  2. dùng kỹ năng nếu có ít nhất `abilityMinThreats` lính người chơi trong `threatRange` tính từ nhà địch;
  3. siêu lính: đủ vàng thì gọi với xác suất `superChance` (luôn gọi nếu đang để dành); siêu lính sẵn sàng mà chưa đủ vàng thì với xác suất `superSaveChance` bắt đầu **để dành**: không xây, chỉ gọi lính thường khi trên sân còn dưới `saveMinArmy` lính, đủ vàng là gọi siêu lính ngay;
  4. xây (lắp súng/pháo, đủ ô thì xây tầng) với xác suất `buildChance` (không xây khi đang để dành);
  5. còn lại gọi lính thường, chọn theo `roleWeights` trong số lính đủ vàng.

  Có 4 profile: defensive, balanced, aggressive, rusher. Tám màn hiện có (trận chính và 7 màn thử) đều dùng balanced.
- **AI luôn lên đời trước người chơi** (`EvolutionBattleGame._keepAiAhead`, `aiEvolveLeadAt` trong difficulties.json): khi AI chưa ở thời cao hơn người chơi và thanh XP của người chơi đã đầy tới mốc của độ khó (Dễ 95%, Thường 85%, Khó 70%, Ác Mộng 50%), AI lên thời ngay, không cần XP của chính nó (XP của AI trừ ngưỡng, không âm). Nếu người chơi bấm Tiến hóa khi AI chưa dẫn trước (ví dụ nhận cả cục XP trong một frame), AI lên thời trước rồi người chơi mới lên. Luật này chỉ chạy khi có AI địch; AI vẫn tự tiến hóa sớm hơn bằng XP của nó như cũ, nhưng không vượt quá `aiMaxEraLead` thời so với người chơi (Dễ, Thường, Khó 1; Ác Mộng 2; `EvolveBlock.aiLeadCapped`). Không có giới hạn này thì AI đang thắng tự lên thêm thời nữa và lăn cầu tuyết (người chơi Thời 05 gặp AI Thời 07).
- **HUD:** `EraPanel` (tên thời, thanh XP, nút Tiến hóa sáng khi đủ), `AbilityButton` (đếm ngược mở khóa / hồi chiêu), chip "Địch · Thời NN" cạnh nút tạm dừng, `EvolveBanner` (dải vàng khi người chơi lên thời, dải đỏ "Đối phương lên …" khi địch lên thời). Màn kết quả có thêm dòng thời đạt được.
- **Thu gọn thanh dưới:** nút mũi tên ở cuối thanh triệu hồi chuyển giữa hai bố cục. Đầy đủ: thẻ quân lớn có tên, nút Xây dựng và kỹ năng xếp trên ô vàng. Thu gọn: tất cả trên một hàng thấp (nút 42, thẻ 60 chỉ có ảnh và giá, ô vàng nhỏ), để trên điện thoại thanh dưới không che chân lính và mặt đất. Lựa chọn nằm trong `BattleHud.compact` và được lưu trên máy (`UiPreferences`, khóa `hud.compact`, qua shared_preferences): trận sau và cả lần mở app sau đều mở đúng như người chơi để lại. Nếu kho lưu của máy lỗi, lựa chọn chỉ giữ trong lúc app chạy. Chữ "Kéo ngang để xem toàn chiến trường" tự mờ sau `BattleHud.hintSeconds` (6 giây) và ẩn ở bố cục thu gọn.

## 7. Kỹ năng riêng của lính

Mỗi lính thường có 1 kỹ năng, siêu lính có 2, khai báo trong `assets/configs/skills.json` và gắn vào lính qua `units.json` `skillIds`. Màn Quân đội liệt kê tên kỹ năng (chạm để xem mô tả).

| Kiểu (`kind`) | Cách chạy | Kỹ năng đang dùng |
|---|---|---|
| `strike` | Đổi một đòn đánh: `trigger: every` mỗi đòn thứ N, `opening` đòn đầu tiên (nạp lại sau `rearmSeconds` không đánh nếu có). Có thể nhân sát thương, choáng, xuyên thêm mục tiêu, đánh lan, hất lùi (giới hạn cỡ lính), đốt, xuyên giáp (`armorPierce`, bỏ qua phòng thủ), đổi kiểu đạn; `killHaste` tăng tốc chạy sau mỗi lần hạ địch; `suppress` + `suppressSeconds` làm mục tiêu đánh chậm (áp chế; `every: 1` cho mọi phát); `expose` + `exposeSeconds` khóa mục tiêu (mọi đòn trúng nó mạnh thêm, kể cả cháy); `jamSeconds` gây nhiễu (kỹ năng của mục tiêu ngừng chạy, lính miễn khống chế thì miễn); `lifesteal` hút hồn: kẻ đánh hồi máu bằng phần đó của máu lính bị trúng thật sự mất (`every: 1` cho mọi đòn), có hồn ma nhỏ bay về khi hồi từ 3 máu trở lên (`SoulDrainEffect`) | Đập Đá, Lao Xuyên, Vồ Mồi, Dậm Đất, Tên Lửa, Xung Phong, Nhát Xẻ Giáp, Loạt Tên Cao, Cú Đâm Thương, Phát Bắn Chí Mạng, Đạn Ghém, Đạn Nổ, Đạn Xuyên, Xung Hơi, Lựu Đạn Choáng, Hỏa Lực Áp Chế, Lướt Bắn, Khóa Mục Tiêu, Xung EMP |
| `pulse` | Mỗi `interval` giây (và ngay khi xuất hiện nếu `onSpawn`), tác dụng lên đồng minh trong `radius`: hồi máu (kèm gỡ choáng/cháy nếu `cleanse`), khiên hút sát thương, tăng sát thương, tăng tốc đánh (`rally`) hồi máu theo giây (`regen`: `amount` HP mỗi giây trong `duration`, bỏ qua lính đầy máu) hoặc hút hồn (`drain`: trong `duration`, đòn của đồng minh trúng lính hồi máu bằng `amount` phần sát thương gây ra; quầng oải hương dưới chân); `target: all` hoặc `lowestHp` | Phúc Lành Tổ Tiên, Tiếng Gầm Cổ Đại, Khiên Ánh Dương, Chuông Thanh Tẩy, Trống Trận, Thuốc Hồi Sức, Sửa Chữa Nano |
| `lastStand` | Máu dưới `hpThreshold` thì giảm `damageReduction` sát thương nhận vào trong `duration`, rồi hồi `cooldown` | Tường Ngà |
| `formation` | Cộng `defensePerAlly` phòng thủ cho mỗi lính cùng loại đứng sát (khoảng hở thân ≤ `radius`), tối đa `maxBonus` | Đội Hình Khiên |
| `rangedBlock` | Chặn hẳn một đòn xa, rồi chờ `cooldown` | Tường Đồng |
| `beam` | Mỗi `interval` giây, nếu có lính địch trong `length` phía trước, bắn tia trúng mọi lính địch trên đường; `projectile: plasma` vẽ tia tím | Tia Mặt Trời, Pháo Plasma |
| `resilience` | Bị động: `ccImmune` miễn choáng và hất lùi (kể cả của Đoàn Chiến Xa), `rangedDamageReduction` giảm đòn xa | Thân Đồng |
| `thorns` | Mỗi đòn cận chiến trúng lính này, kẻ đánh nhận lại `reflect` × máu thật sự mất, bỏ qua phòng thủ. Sát thương phản không kích hoạt gai của bên kia | Giáp Gai |
| `volley` | Mỗi `interval` giây bắn `count` phát vào các lính địch đầu hàng trong `range` phía trước, mỗi phát `damage`, nổ lan `splashRadius` nếu có | Cung Thủ Trên Tháp, Lựu Đạn, Pháo Kích Dồn Dập, Loạt Rốc-két |
| `frenzy` | Máu dưới `hpThreshold` thì tốc đánh tăng `amount`; được hồi lên trên ngưỡng thì mất. Thời gian vung tay giữ nguyên | Liều Mạng |
| `entrench` | Đứng yên (chờ trong hàng, đang đánh, bị choáng) đủ `delay` giây thì bật thế thủ giảm `damageReduction`; đi tiếp là mất | Đào Công Sự |
| `plating` | Bị động: mỗi đòn trúng mất thêm `amount` sát thương sau phòng thủ và thế thủ, còn ít nhất 1, trước khiên. Áp cả lên cháy | Giáp Tán Đinh, Vỏ Thép |
| `vent` | Như `beam` nhưng ngắn: mỗi `interval` giây, nếu có địch trong `length` phía trước, mọi lính địch ở đó nhận `damage` (không tính là đòn xa) rồi bị bỏng `burnDps` trong `burnSeconds`; hiệu ứng là đám hơi trắng | Xả Hơi Bỏng |
| `artillery` | Mỗi `interval` giây, nếu có địch trong `range` phía trước: chọn lính địch có nhiều đồng đội đứng quanh nhất (trong 1,5 × `radius`, bằng nhau thì lính đứng trước), cắm cột khói đỏ (`SmokeMarkerEffect`), rồi `count` quả đạn pháo rơi từ trời quanh đó, quả đầu chạm đất sau khoảng `delay` giây, mỗi quả `damage` trong `radius`. Pháo đã gọi vẫn rơi dù người gọi gục | Gọi Pháo Binh |
| `smokeScreen` | Máu dưới `hpThreshold` thì phóng khói (`SmokeScreenEffect`): lính đó và mọi đồng minh trong `radius` nhận ít hơn `amount` sát thương đòn xa trong `duration` giây, rồi chờ `cooldown` | Màn Khói |
| `barrier` | Khiên năng lượng `amount` HP, đầy ngay khi lính xuất hiện; không bị trúng đòn `delay` giây thì nạp lại đầy (vòng xanh lan ra). Dùng chung lớp khiên với xung khiên | Lá Chắn Năng Lượng, Khiên Lượng Tử |
| `deflect` | Bị động: mỗi đòn xa của lính trúng nó, kẻ bắn nhận lại `reflect` × máu thật sự mất, bỏ qua phòng thủ (vòng sáng loé lên). Đòn của súng/pháo không bị dội. Tắt khi bị nhiễu | Lá Chắn Phản Xạ |
| `airborne` | Bị động: bay trên đầu trận. Mọi đòn không phải đạn bay (cận chiến, hơi nóng, cháy, đòn quét) mất `damageReduction`; không bị hất lùi; mìn không nổ | Bay Lượn |
| `siege` | Đòn đánh vào căn cứ nhân `baseDamageMultiplier` | Búa Phá Thành |
| `reassemble` | Lần đầu bị hạ, lính đổ sụp (clip death) ở 1 máu thay vì chết, không tính là bị hạ. Trong `delay` giây nó không nhận sát thương, không được hồi máu, không đi, không đánh; cháy và choáng bị xóa. Rồi đứng dậy (clip idle, quầng tím) với `amount` × máu tối đa. Lần sau bị hạ là chết thật | Hồi Cốt |

- **Dữ liệu và logic:** `StatusEffects` và `UnitSkills` là Dart thuần (domain); `SkillSystem` (engine) chạy đồng hồ, xung, tia; `CombatSystem` hỏi `SkillSystem.prepareAttack` khi lính bắt đầu đánh, `StrikeQueue` báo `onUnitHit` để áp choáng/đốt/hất lùi lên từng lính trúng đòn. `StrikeBonus` được dùng lại, không cấp phát mỗi đòn.
- **Đốt** gây sát thương chuẩn (bỏ qua phòng thủ) theo từng cụm 0,5 giây; lính chết vì cháy tính mạng hạ, vàng và XP cho phe châm lửa.
- **Tốc đánh:** `StatusEffects.attackSpeedMultiplier` = 1 + Trống Trận + Liều Mạng − Hỏa Lực Áp Chế, không dưới 20% (`StatusEffects.minAttackSpeed`). `UnitBrain` chia thời gian chờ giữa hai đòn cho hệ số này nhưng không ngắn hơn thời gian vung tay + 0,05 giây.
- **Không chồng:** hiệu ứng cùng loại lấy giá trị lớn hơn và làm mới thời gian; khiên giữ lớp lớn hơn.
- **Lính bị choáng** không phát xung hay bắn tia; kỹ năng bị động vẫn chạy.
- **Lính bị nhiễu** (Xung EMP) thì cả `SkillSystem` bỏ qua: không xung, tia, loạt bắn, gọi pháo, màn khói, khiên năng lượng, lá chắn phản xạ; đòn đánh thành đòn thường và không đếm vào đòn thứ N. Phòng thủ, giáp tán đinh, bay lượn vẫn giữ.
- **Kỹ năng không bao giờ trúng căn cứ:** đòn đánh vào căn cứ là đòn thường, không tính vào bộ đếm đòn thứ N và không dùng mất đòn mở màn. Ngoại lệ: buff tăng sát thương (Tiếng Gầm) áp lên mọi đòn, và kỹ năng `siege` (Búa Phá Thành) chỉ tác dụng lên căn cứ.
- **Thứ tự khi một đòn trúng lính:** sát thương (qua phòng thủ, trừ khi xuyên giáp) → chặn / khóa mục tiêu (cộng thêm) / giảm đòn xa / màn khói (đòn xa) hoặc bay lượn (đòn còn lại) / thế thủ / giáp tán đinh / khiên của nạn nhân → `onUnitHit` báo về `SkillSystem.applyHit` với số máu thật mất: áp choáng, đốt, hất lùi nếu nạn nhân còn sống, rồi phản gai nếu là đòn cận chiến, hoặc lá chắn phản xạ nếu là đòn xa.
- **Hiển thị** (vẽ bằng hình đơn giản trên lính): sao vàng quay khi choáng, lửa khi cháy, bong bóng xanh khi có khiên, vòng cung ngà khi thế thủ, vầng dưới chân (vàng cam: tăng sát thương, xanh lá: tăng tốc hoặc đang hồi máu, đỏ cam: tăng tốc đánh, đồng: đội hình), vòng đồng khi chặn đòn xa, vệt đạn xám vụt qua đầu khi bị áp chế, dù màu phe khi lính dù đang rơi, hồng tâm tím khi bị khóa mục tiêu, tia điện tím trên đầu khi bị nhiễu; vòng sáng lan ra khi hồi máu / tạo khiên / gầm; tia vàng của Tia Mặt Trời.

## 8. Quy tắc

1. **Dữ liệu tách khỏi logic.** Chỉ số, kinh tế, công thức, giới hạn, animation đều nằm trong `assets/configs/`; vị trí xếp tầng nằm trong art.
2. **Không phụ thuộc cứng số realm, số thời, số lính, số súng/pháo.**
3. **Config sai thì dừng sớm**, liệt kê mọi lỗi (gồm bộ animation thiếu clip, windup vượt nhịp đánh, súng/pháo sai thời, kỹ năng thời đại, kỹ năng lính hoặc AI profile không tồn tại, tham số kỹ năng sai, `aiEvolveLeadAt` ngoài (0, 1], `aiMaxEraLead` dưới 1, `superSaveChance` ngoài [0, 1], `saveMinArmy` âm, `defenseScaling` của thời không dương, thu nhập thời âm, màn bắt đầu ở thời chưa thiết kế).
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

Test (245, cộng 16 báo cáo cân bằng chỉ chạy khi gọi):

| Nhóm | Nội dung |
|---|---|
| `test/data/preferences/` | Thanh dưới mặc định không thu gọn; thu gọn thì được lưu và mở lại app vẫn thu gọn (cả kho trong bộ nhớ lẫn shared_preferences giả lập) |
| `test/data/config/` | Nạp config thật; config sai bị bắt kèm thông báo rõ (gồm kỹ năng thời đại / kỹ năng lính lạ, kỹ năng thời đại tốn KN quá thanh, lò xo chuyển động thứ cấp sai, đòn mỗi N thiếu N, mốc AI dẫn trước sai, thiếu AI profile, phun trào có bỏng mà thiếu thời gian, sóng không có con nào, hồi sinh quá đầy máu, hút hồn trên 1); Địa Ngục đủ 7 thời và 7 thử thời, cùng đường kinh tế và giáp với Hạ Giới, từ Thời 03 giá quân, súng/pháo và KN kỹ năng bằng Hạ Giới |
| `test/features/battle/domain/` | Sát thương, ví vàng, kinh tế + XP, luật triệu hồi, chỉ số theo độ khó, PrepareBattle, EraProgression, StatusEffects (choáng, đốt, chặn, giảm sát thương, khiên, buff, tốc đánh, giáp tán đinh, hồi máu theo giây, áp chế, màn khói, bay lượn, khóa mục tiêu, nhiễu, thời gian từ đòn cuối), UnitSkills (đòn thứ N, đòn mở màn) |
| `test/features/battle/engine/unit_brain_test.dart` | State machine của lính, choáng, tăng tốc, tốc đánh |
| `test/features/battle/engine/rig_animator_test.dart` | Keyframe (mượt qua khoá, nối vòng lặp, alpha không vượt), kế thừa bộ animation, đi/đánh/trúng đòn, tốc độ clip, hoà clip, bắt đầu giữa clip, co giãn quanh bàn chân, bộ phận ẩn khi nghỉ (chớp lửa đầu nòng), đường cong không vượt khoá, co gối khi bước, lò xo (đầu trễ khi thân xoay rồi bắt kịp, ngả khi khởi hành và khi bị đẩy, không vượt max), dồn trọng tâm lệch pha giữa các lính, hoà clip không cộng lò xo hai lần |
| `test/features/battle/engine/turrets_and_strikes_test.dart` | Vung tay trước khi trúng, hủy đòn khi người đánh chết, xây tầng, lắp/bán súng/pháo, tầm bắn, nổ lan, xuyên, tia nóng dần, loạt rốc-két rải đều hàng địch, tên lửa xuyên giáp, sét Tesla nhảy và yếu dần, đạn ray xuyên hàng bỏ qua giáp, AI địch tự xây |
| `test/features/battle/engine/enemy_commander_test.dart` | AI dùng kỹ năng khi bị áp sát, giữ kỹ năng khi chưa đủ lính tới gần; để dành vàng gọi siêu lính mà vẫn giữ đủ quân |
| `test/balance/main_match_balance_test.dart` | Trọn trận chính với bot: ở Thường người chơi chăm chú (seed 1, 3) vào Thời 07 trong 12–20 phút, mỗi thời 45–300 giây, thắng trước phút 32; ở Dễ người chơi thông thường thắng trước phút 20, người chơi thụ động vẫn đi đủ 7 thời và thắng trước phút 35 |
| `test/features/battle/engine/evolution_battle_game_test.dart` | Camera, triệu hồi, vàng khởi đầu theo màn, thu nhập, giao tranh, xếp hàng, thắng, thua, AI ra quân |
| `test/features/battle/engine/evolution_and_abilities_test.dart` | XP từ hạ lính và đánh nhà, tiến hóa (roster, súng/pháo, nhà, máu, kỹ năng), chặn ở thời chưa thiết kế, khóa/hồi kỹ năng, tốn KN khi dùng kỹ năng (cả AI, theo độ khó), Mưa Đá Núi Lửa, Đoàn Chiến Xa, Đàn Ưng Thép, Hạm Đội Pháo Kích, Trận Địa Mìn (nổ dưới chân, chờ người giẫm, tự tắt, trực thăng bay qua không nổ), Đổ Bộ Đường Không (lính dù đáp sau tuyến đầu, chưa đánh khi đang rơi, không tốn vàng, bị chặn khi đủ quân), Pháo Quỹ Đạo (quét từ tuyến đầu địch về sau, không quá 700), trận chính đi đủ Thời 01 → 07 rồi dừng ở thời cuối, AI tiến hóa và dùng kỹ năng (mạnh theo độ khó), AI luôn lên đời trước người chơi nhưng không vượt quá `aiMaxEraLead`, lính đi lọt qua siêu lính cùng phe (còn lính thường thì vẫn chặn) |
| `test/features/battle/engine/unit_skills_test.dart` | Từng kỹ năng của 42 lính (Thời 01–07) trong trận thật, và mạng hạ do cháy |
| `test/features/battle/engine/infernal_realm_test.dart` | Trận chính Địa Ngục bắt đầu ở Hồng Hoang Ngục (quân, súng/pháo, nhà, nền lưu huỳnh), lên Âm Phủ Cổ (quân, súng/pháo, nhà, kỹ năng, nền sông Vong Xuyên) rồi dừng vì Thời 03 chưa thiết kế; Mạch Dung Nham Phun Trào (dải từ tuyến đầu địch, hất lùi, bỏng, không quá dải, không trúng quân mình hay nhà); đi đủ Thời 01 → 07 với nền riêng mỗi thời rồi dừng ở thời cuối; Xích Phán Quyết, Bẫy Xích Hồn, Đổ Bộ Quỷ Dơi, Hố Đen Vực Thẳm; kỹ năng lính Thời 01 (Chùy Nung, Nanh Lửa, Ánh Ma Trơi, Da Dung Nham, Hơi Thở Lưu Huỳnh); Thời 02: Hồi Cốt (đứng dậy một lần với 40% máu, không nhận đòn khi đang ráp xương, chỉ tính một mạng), Tên Đoạt Hồn, Xung Phong Hút Hồn, Gọi Hồn, Nuốt Hồn, Đèn Dẫn Hồn, Sóng Vong Xuyên (hai sóng, đẩy lùi, choáng, không trúng quân mình hay nhà) |
| `test/features/battle/presentation/` | Màn kết quả, nút kỹ năng thời đại (nhãn giá KN, không bấm được khi thiếu KN) |
| `test/app/app_navigation_test.dart` | Menu (Trận đấu, Thử thời, Quân đội, Cài đặt) → bản đồ đảo nổi (Thiên Giới cao hơn Hạ Giới, Địa Ngục thấp hơn; Thiên Giới bị khóa; chọn đảo bằng bảng tên hoặc thân đảo; Địa Ngục ghi "Đã mở 1/7 thời" và vào được trận của nó) → danh sách Thử Thời → Trận chính (HUD, XP, nút Tiến hóa, thời của địch, bảng Xây dựng, tạm dừng, thoát về bản đồ); thu gọn thanh triệu hồi thành một hàng thấp (thẻ nhỏ không tên, nằm thấp hơn), trận sau vẫn thu gọn, mở lại được; chữ gợi ý kéo ngang tự mờ |

## 10. Việc tiếp theo

- Địa Ngục đã đủ 7 thời. Việc còn lại là hình riêng hơn cho Thời 03–07: hiện quân dùng lại bộ animation và chỉ số của thời Hạ Giới cùng số, nền dùng lại hình nền Hạ Giới tô màu khác.
- Thiên Giới: chỉ cần thêm thời, lính, súng/pháo, kỹ năng và một màn `mode: match` vào config rồi bật `playable`.
- Cân bằng còn mở:
  - Ở Thường, người chơi kiểu thông thường (bấm kỹ năng khi sáng nhưng gọi lính ngẫu nhiên, không để dành siêu lính) giằng co ở Thời 07 tới phút 40. Đã có từ trước lượt tăng kỹ năng. Cần một cơ chế phá thế giằng co ở thời cuối.
  - Trận chính Địa Ngục đủ 7 thời chạy giống Hạ Giới: ở Thường, bot chăm chú lên Thời 07 ở phút 14–16 và thắng 4/4 trận ở phút 21–28; bot thông thường và thụ động giằng co ở thời cuối tới phút 40, cùng vấn đề phá thế giằng co ở trên.
  - Độ Khó đang quá khó: bot chăm chú thua ngay Thời 01–04.
  - Kỹ năng riêng từng lính chưa đo.
  - AI hầu như không gọi siêu lính khi bị ép liên tục.

  Xem mục 11.
- Hiệu ứng kỹ năng hiện là hình vẽ đơn giản; giai đoạn hoàn thiện thay bằng hiệu ứng đẹp hơn và âm thanh.
- Giai đoạn 4 (xem `docs/design/game_design.md`).

## 11. Cân bằng

Cân bằng được kiểm bằng **trận đấu giữa bot và AI**, chạy không giao diện, nhanh hơn thời gian thật khoảng 200 lần (một trận 25 phút mất khoảng 6 giây).

- **Bot người chơi** (`test/helpers/player_bot.dart`, `BotStyle`), ba kiểu:
  - `plain` (thụ động) chơi như AI: kỹ năng chỉ khi nhà bị áp sát, siêu lính khi tình cờ đủ vàng, gọi lính bất kỳ.
  - `casual` (thông thường) bấm kỹ năng ngay khi sẵn sàng và có từ 3 lính địch trên sân; còn lại như `plain`.
  - `smart` (chăm chú) bắn kỹ năng như `casual`, để dành gọi siêu lính, giữ đội hình (xe tăng đi đầu, nhiều lính đánh xa).
- **Báo cáo** (gắn tag `sim`, bỏ qua khi chạy test thường):

```powershell
$env:SIM_BOT = "smart"; $env:SIM_DIFFICULTY = "normal"; $env:SIM_SEEDS = "1,2,3,4"; flutter test --run-skipped --tags sim test/balance/match_report_test.dart
```

Báo cáo in mỗi 30 giây: thời, vàng, XP, máu hai nhà, số lính, vị trí tiền tuyến. Cuối trận in kết quả, số lần dùng kỹ năng, số siêu lính, súng/pháo, nơi lính chết ở thời cuối. Biến môi trường khác: `SIM_STAGE` (mặc định `mortal_match`), `SIM_MINUTES` (40). `ability_potency_test.dart` in giá trị nhận lại của kỹ năng thời đại (mục 6).

**Kết quả hiện tại, trận chính 7 thời:**

| Độ khó | Bot | Kết quả |
|---|---|---|
| Dễ | plain | thắng 5/6, ở phút 19–35 (1 trận giằng co tới phút 40) |
| Dễ | casual | thắng 6/6, ở phút 9–21 (thường thắng ngay Thời 04–06) |
| Thường | smart | thắng 6/6, ở phút 20–26; vào Thời 07 ở phút 14–16, mỗi thời khoảng 2–2,5 phút |
| Thường | casual | giằng co tới phút 40 ở 6/6 (với kỹ năng cũ cũng 5/6) |
| Thường | plain | giằng co tới phút 40 ở 6/6 |
| Khó | smart | thua 4/4, ngay Thời 01–04 (đo trước lượt tăng kỹ năng) |

**Đã chỉnh:**
1. **Hệ số phòng thủ theo thời** (mục 5). Đây là nguyên nhân chính của thế giằng co ở Thời 06–07: lính cùng thời mất 26–36 giây để hạ nhau thay vì khoảng 10 giây.
2. **Thu nhập thụ động theo thời** (mục 5). Trước đây ở Thời 03–04, cả hai phe chỉ nuôi được 1–3 lính.
3. **Siêu lính không chặn đồng đội** (mục 5). Trước đây Titan đứng đầu hàng đấu tay đôi 70 giây với Cỗ Máy Bộ Chiến, trong khi 20 lính sau lưng đứng chờ. Mô phỏng thấy tiền tuyến đứng im tới từng pixel suốt 1,5 phút.
4. **Kỹ năng thời đại.** Lần đầu, Thời 03, 04, 05, 07 được nâng cho ngang Thời 01–02. Lần sau, cả 7 kỹ năng được nâng để đáng số KN bỏ ra (mục 6): sát thương cao hơn, nhiều phát hơn, tồn tại lâu hơn (mưa đá 4,5 giây, mìn 45 giây, cột sáng 5,5 giây), thả 6 lính dù.
5. **AI:**
   - để dành gọi siêu lính (`superSaveChance`, `saveMinArmy`);
   - không đi trước quá `aiMaxEraLead` thời;
   - kỹ năng mạnh theo độ khó.

   Luật "AI dùng kỹ năng khi người chơi đông quân" đã thử rồi bỏ: khi kỹ năng đã mạnh, nó không còn phá được thế giằng co, chỉ làm người chơi chăm chú thắng chậm hơn.

Bài test `main_match_balance_test.dart` giữ các con số này. Nó báo lỗi khi một thay đổi config làm trận cuối giằng co trở lại, hoặc làm nhịp lên thời lệch hẳn.
