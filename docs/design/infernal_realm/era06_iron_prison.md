# Địa Ngục · Thời 06 – Ngục Thép (Iron Prison)

Trạng thái: **Concept v1, đã vào game.** Cái bóng của Thời Hiện Đại ở Hạ Giới. Quy tắc phong cách chung: `realm_overview.md`.

- Concept art (SVG, tỷ lệ 2×): `docs/design/infernal_realm/art/era06/`

## 1. Không khí và bảng màu

Âm Phủ thành nhà ngục thép khổng lồ: tháp canh, đèn pha, dây thép gai, khói lưu huỳnh. Quỷ mặc quân phục, đội mũ sắt có lỗ cho sừng, lái xe và xe tăng gắn sừng, trực thăng cánh dơi.

| Nhóm | Sáng | Tối |
|---|---|---|
| Thép quân dụng (ô liu tro) | `#5E5E50` | `#40403A` |
| Thép đen | `#45424A` | `#2C2A30` |
| Da quỷ (tím xám) | `#76687C` | `#54485A` |
| Vải quân phục | `#6A6458` | `#4A463E` |
| Sừng, xương | `#F2E7CF` | `#CDBB96` |
| Đèn, lửa nòng | `#FF8A2B` (lõi `#FFD27A`) | `#E2401E` |
| Hồn ma | `#E9E2FF` | `#B9A8E8` |
| **Phe người chơi / đối phương** | `#2FB5A8` / `#D9483B` | `#1D7F77` / `#9C2B22` |

## 2. Sáu nhân vật

Chỉ số giống Thời 06 của Hạ Giới.

| ID | Tên | Vai trò | Bộ animation · mẫu Hạ Giới | Giá | HP | Sát thương | Phòng thủ | Tốc chạy | Tốc đánh | Tầm |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| `riot_demon` | Riot Demon · Quỷ Khiên Chống Bạo | Cận chiến | `biped_shield` (nhỏ) · shield_trooper | 920 | 2050 | 228 | 96 | 46 | 1,0 | 44 |
| `hellfire_gunner` | Hellfire Gunner · Quỷ Súng Máy | Đánh xa | `biped_musket` · machine_gunner | 1180 | 1060 | 74 | 33 | 44 | 2,0 | 290 |
| `horned_buggy` | Horned Buggy · Xe Sừng | Đột kích | `jeep` · scout_jeep | 1620 | 2400 | 150 | 86 | 112 | 1,4 | 130 |
| `signal_imp` | Signal Imp · Quỷ Liên Lạc | Hỗ trợ | `biped_musket` · radio_operator | 1350 | 1190 | 92 | 43 | 44 | 0,7 | 220 |
| `horned_tank` | Horned Tank · Xe Tăng Sừng | Đỡ đòn | `tank` · battle_tank | 2620 | 6900 | 300 | 190 | 30 | 0,45 | 150 |
| `bat_gunship` | Bat Gunship · Trực Thăng Cánh Dơi | **Siêu lính** | `gunship` · gunship | 11800 | 18800 | 260 | 150 | 34 | 0,6 | 330 |

- **Quỷ Khiên Chống Bạo:** quỷ đội mũ sắt có lỗ sừng, khiên chống bạo trong suốt màu khói, dùi cui sắt. Màu phe: băng tay, dải trên khiên, khăn. *Lựu Đạn Lưu Huỳnh (Brimstone Flash):* mỗi đòn thứ 4 ném lựu đạn nổ lan 70, choáng 1 giây.
- **Quỷ Súng Máy:** quỷ to vai, súng máy nòng xoắn có băng đạn. Màu phe: khăn, đai, mũ. *Hỏa Lực Áp Chế (Suppressive Fire):* mỗi phát làm mục tiêu đánh chậm 25% trong 1,5 giây.
- **Xe Sừng:** xe việt dã thân đen, cản trước là cặp sừng trâu, quỷ lái và quỷ bắn súng máy trên nóc. Màu phe: cờ, dải trên thân. *Lướt Bắn (Strafing Run):* phát đầu ×2, xuyên thêm 2 mục tiêu; nạp lại sau 3 giây.
- **Quỷ Liên Lạc:** quỷ nhỏ đeo máy bộ đàm có ăng-ten sừng, súng ngắn. Màu phe: khăn, băng tay, dải trên máy. *Gọi Pháo (Call Artillery):* mỗi 9 giây đánh dấu nhóm địch đông nhất trong 560 và gọi 3 quả pháo, mỗi quả 120, nổ lan 70.
- **Xe Tăng Sừng:** xe tăng thép đen, tháp pháo có hai sừng cong, mắt đèn đỏ cam. Màu phe: dải trên tháp, cờ. *Khói Lưu Huỳnh (Sulfur Smoke):* máu dưới 70% thì phóng khói, quân trong 180 nhận ít hơn 40% đạn trong 5 giây; hồi 15 giây.
- **Trực Thăng Cánh Dơi:** trực thăng thân đen, cánh quạt như cánh dơi, mũi có mặt quỷ, giàn rốc-két. Màu phe: dải trên đuôi, cờ nhỏ. *Bay Lượn (Hover):* đòn không phải đạn bay mất 50%. *Loạt Rốc-két (Rocket Salvo):* mỗi 7 giây bắn 4 rốc-két vào lính địch trong 380, mỗi phát 170, nổ lan 50.

## 3. Nhà, súng/pháo và kỹ năng thời đại

| Thành phần | Thiết kế | Thông số |
|---|---|---|
| Nhà – **Ngục Thép Sừng** | Khối bê tông thép đen, cổng ngục song sắt, tháp canh có đèn pha, dây thép gai, cặp sừng thép trên nóc, cờ màu phe. Tầng thêm: sàn bê tông có bao cát. | Máu 10.486 |
| **Pháo Tự Động Sừng** (Horned Autocannon) · mẫu turret_autocannon | Pháo tự động nòng đôi, xuyên 2. | 1.900 vàng · 80 · 0,3 giây · tầm 650 |
| **Giàn Rốc-két Lưu Huỳnh** (Sulfur Rocket Rack) · mẫu turret_rocket_battery | Giàn 4 rốc-két đầu sừng. | 2.500 vàng · 4 × 150 · 4,5 giây · tầm 820 · nổ lan 55 |
| **Tên Lửa Đoạt Hồn** (Soul Seeker) · mẫu turret_guided_missile | Bệ phóng tên lửa có mắt quỷ dẫn đường, xuyên giáp. | 3.100 vàng · 640 · 6 giây · tầm 1.000 |
| Kỹ năng – **Đổ Bộ Quỷ Dơi** (Bat Drop) | Một máy bay vận tải thả 6 Quỷ Súng Máy bằng dù sau tuyến đầu quân mình. | Hồi 100 giây · tốn 4.800 KN |

Nền chiến trường `steelPrison`: dáng thành phố của Thời 06 Hạ Giới, nhà cao tầng thành tháp ngục thép dưới trời khói tím.
