# Địa Ngục · Thời 04 – Hỏa Ngục (Hellfire)

Trạng thái: **Concept v1, đã vào game.** Cái bóng của Thời Thuốc Súng ở Hạ Giới. Quy tắc phong cách chung: `realm_overview.md`.

- Concept art (SVG, tỷ lệ 2×): `docs/design/infernal_realm/art/era04/`

## 1. Không khí và bảng màu

Thuốc súng xuống Âm Phủ thành lưu huỳnh: biển dung nham, thuyền ma buồm rách, pháo đài đá đen có lỗ châu mai đỏ lửa. Quỷ mặc áo khoác dài, đội mũ ba góc, cầm súng hỏa mai nòng sừng.

| Nhóm | Sáng | Tối |
|---|---|---|
| Da quỷ (tím tro) | `#7C5E7A` | `#5A4258` |
| Áo khoác đen | `#3E3842` | `#28232C` |
| Đồng thau súng | `#C9912C` | `#8E6420` |
| Gỗ cháy | `#5A4038` | `#3C2A24` |
| Lưu huỳnh | `#E8D25A` | `#B49A2E` |
| Xương, sừng | `#F2E7CF` | `#CDBB96` |
| Lửa, dung nham | `#FF8A2B` (lõi `#FFD27A`) | `#E2401E` |
| **Phe người chơi / đối phương** | `#2FB5A8` / `#D9483B` | `#1D7F77` / `#9C2B22` |

## 2. Sáu nhân vật

Chỉ số giống Thời 04 của Hạ Giới.

| ID | Tên | Vai trò | Bộ animation · mẫu Hạ Giới | Giá | HP | Sát thương | Phòng thủ | Tốc chạy | Tốc đánh | Tầm |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| `pitchfork_devil` | Pitchfork Devil · Quỷ Chĩa Ba | Cận chiến | `biped_thrust` · bayonet_infantry | 340 | 750 | 84 | 36 | 48 | 1,0 | 42 |
| `brimstone_musketeer` | Brimstone Musketeer · Quỷ Súng Hỏa Mai | Đánh xa | `biped_musket` · musketeer | 440 | 390 | 105 | 12 | 46 | 0,5 | 270 |
| `nightmare_dragoon` | Nightmare Dragoon · Kỵ Binh Ngựa Ác Mộng | Đột kích | `cavalry_gun` · dragoon | 600 | 880 | 92 | 32 | 104 | 0,9 | 120 |
| `war_drum_demon` | War Drum Demon · Quỷ Trống Trận | Hỗ trợ | `biped_drum` · war_drummer | 500 | 440 | 34 | 16 | 44 | 0,7 | 140 |
| `cauldron_ogre` | Cauldron Ogre · Quỷ Vác Vạc Dầu | Đỡ đòn | `biped_swing` (lớn) · grenadier | 950 | 2550 | 86 | 72 | 30 | 0,6 | 44 |
| `ghost_galleon` | Ghost Galleon · Thuyền Ma Hỏa Ngục | **Siêu lính** | `bombard` · great_bombard | 4400 | 7000 | 230 | 60 | 14 | 0,25 | 330 |

- **Quỷ Chĩa Ba:** quỷ nhỏ mũ ba góc, áo khoác, đuôi mũi tên, đâm chĩa ba đồng. Màu phe: dải chéo, nơ mũ, cổ tay áo. *Cuồng Nộ (Hellish Fury):* máu dưới 40% thì đánh nhanh hơn 50%.
- **Quỷ Súng Hỏa Mai:** quỷ cao gầy, súng hỏa mai nòng sừng, túi thuốc lưu huỳnh. Màu phe: khăn cổ, nơ mũ, dây đeo. *Đạn Lưu Huỳnh (Brimstone Shot):* mỗi phát thứ 3 gấp đôi sát thương và làm bỏng 10 sát thương/giây trong 3 giây.
- **Kỵ Binh Ngựa Ác Mộng:** quỷ cưỡi ngựa đen bờm lửa, móng lửa, bắn súng ngắn. Màu phe: vải yên, khăn choàng, chùm lông mũ. *Đạn Ghém (Scattershot):* mỗi phát thứ 2 nổ lan 60 và hất lùi lính nhỏ 30.
- **Quỷ Trống Trận:** quỷ béo đánh trống da trâu khổng lồ đeo trước bụng. Màu phe: dây trống, mặt trống, khăn. *Trống Âm Phủ (Infernal Drums):* mỗi 6 giây quân mình trong 200 đánh nhanh hơn 30% trong 4 giây.
- **Quỷ Vác Vạc Dầu:** quỷ khổng lồ vai u, vác vạc dầu sôi sau lưng, tay cầm muôi sắt to. Màu phe: tạp dề, đai, dải trên vạc. *Hắt Vạc Dầu (Boiling Oil):* mỗi 7 giây hắt một muôi dầu sôi tới lính địch trong 240, 90 sát thương, nổ lan 70.
- **Thuyền Ma Hỏa Ngục:** thuyền buồm rách thân đen nổi trên một mảng dung nham, mũi có đầu lâu, một khẩu đại bác nòng sừng trên boong, hai quỷ thủy thủ. Màu phe: buồm, cờ đuôi nheo, dải mạn. *Đạn Nổ (Explosive Shell):* mọi phát nổ lan 90. *Pháo Kích Dồn Dập (Barrage):* mỗi 12 giây bắn 4 quả bom dung nham vào lính địch trong 520, mỗi quả 120, nổ lan 60.

## 3. Nhà, súng/pháo và kỹ năng thời đại

| Thành phần | Thiết kế | Thông số |
|---|---|---|
| Nhà – **Pháo Đài Hỏa Ngục** | Pháo đài đá đen hình sao, lỗ châu mai đỏ lửa, cổng sắt đầu lâu, cờ màu phe, thùng thuốc súng. Tầng thêm: sàn pháo có lan can sắt. | Máu 4.096 |
| **Súng Loạt Hỏa Ngục** (Hellfire Volley Gun) · mẫu turret_organ_gun | Giàn nhiều nòng sừng trên giá đá, bắn nhanh. | 700 vàng · 46 · 0,5 giây · tầm 560 |
| **Đại Bác Quỷ** (Demon Cannon) · mẫu turret_naval_cannon | Đại bác đúc hình mặt quỷ há miệng, đạn xuyên 3. | 1.050 vàng · 190 · 3 giây · tầm 700 · xuyên 3 |
| **Cối Lưu Huỳnh** (Brimstone Mortar) · mẫu turret_mortar | Cối ngắn nòng như cái vạc, bắn bom dung nham bay cao. | 1.350 vàng · 250 · 5,5 giây · tầm 840 · nổ lan 130 |
| Kỹ năng – **Pháo Kích Thuyền Ma** (Ghost Fleet Barrage) | Hạm đội thuyền ma ngoài biển lửa bắn 10 quả bom dung nham thành dải 640 từ lính địch đầu hàng lùi về sau; mỗi quả 250, nổ lan 70, hất lùi 30. | Hồi 90 giây · tốn 1.800 KN |

Nền chiến trường `fireSea`: dáng bến cảng của Thời 04 Hạ Giới, biển thành dung nham, tàu thành thuyền ma.
