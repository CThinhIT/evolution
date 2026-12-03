# Địa Ngục · Thời 05 – Lò Luyện Ngục (Soul Foundry)

Trạng thái: **Concept v1, đã vào game.** Cái bóng của Thời Công Nghiệp ở Hạ Giới. Quy tắc phong cách chung: `realm_overview.md`.

- Concept art (SVG, tỷ lệ 2×): `docs/design/infernal_realm/art/era05/`

## 1. Không khí và bảng màu

Âm Phủ thành xưởng luyện hồn: ống khói nhả khói tím, lò cao đỏ rực, bánh răng xương, xích kéo hồn vào lò. Quỷ đội mũ bảo hộ, mặc yếm da, xúc than, bắn súng hơi.

| Nhóm | Sáng | Tối |
|---|---|---|
| Sắt đen, gang | `#4E4A52` | `#323036` |
| Đồng thau, ống hơi | `#C9912C` | `#8E6420` |
| Da thuộc yếm | `#7A5A44` | `#54402E` |
| Da quỷ (nâu tro) | `#7A6A62` | `#564A44` |
| Than hồng, lò | `#FF8A2B` (lõi `#FFD27A`) | `#E2401E` |
| Hơi hồn | `#E9E2FF` | `#B9A8E8` |
| Xương | `#F2E7CF` | `#CDBB96` |
| **Phe người chơi / đối phương** | `#2FB5A8` / `#D9483B` | `#1D7F77` / `#9C2B22` |

## 2. Sáu nhân vật

Chỉ số giống Thời 05 của Hạ Giới.

| ID | Tên | Vai trò | Bộ animation · mẫu Hạ Giới | Giá | HP | Sát thương | Phòng thủ | Tốc chạy | Tốc đánh | Tầm |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| `coal_shoveler` | Coal Shoveler · Quỷ Xúc Than | Cận chiến | `biped_swing` · sapper | 560 | 1240 | 138 | 58 | 46 | 1,0 | 42 |
| `steam_gunner` | Steam Gunner · Quỷ Súng Hơi | Đánh xa | `biped_musket` · rifleman | 720 | 640 | 172 | 20 | 46 | 0,55 | 300 |
| `iron_horse_rider` | Iron Horse Rider · Kỵ Sĩ Ngựa Sắt | Đột kích | `cavalry` · steam_rider | 980 | 1460 | 150 | 52 | 108 | 0,9 | 46 |
| `furnace_tinker` | Furnace Tinker · Quỷ Thợ Lò | Hỗ trợ | `biped_musket` · field_medic | 820 | 720 | 56 | 26 | 44 | 0,7 | 150 |
| `boiler_brute` | Boiler Brute · Quỷ Giáp Nồi Hơi | Đỡ đòn | `biped_thrust` (lớn) · steam_armor | 1580 | 4200 | 140 | 118 | 30 | 0,6 | 46 |
| `walking_furnace` | Walking Furnace · Lò Luyện Biết Đi | **Siêu lính** | `ironclad` · land_ironclad | 7200 | 11500 | 340 | 96 | 16 | 0,3 | 300 |

- **Quỷ Xúc Than:** quỷ thấp đậm, mũ bảo hộ có đèn, yếm da, xẻng than đỏ. Màu phe: khăn cổ, băng tay, dải mũ. *Đào Hầm (Dig In):* đứng yên 1,5 giây thì nhận ít hơn 25% sát thương.
- **Quỷ Súng Hơi:** quỷ gầy đeo kính bảo hộ, súng trường có bình hơi đồng. Màu phe: khăn, dây đeo, vạt áo. *Đạn Xuyên Hơi (Steam Bore):* mỗi phát thứ 3 xuyên thêm 2 mục tiêu.
- **Kỵ Sĩ Ngựa Sắt:** quỷ cưỡi ngựa sắt có lò than trong ngực, ống khói sau lưng. Màu phe: vải yên, khăn, cờ nhỏ. *Xung Hơi Lò (Furnace Ram):* đòn đầu ×2, hất lùi 50 lính tới cỡ vừa, bỏng 12/giây trong 3 giây; nạp lại sau 3 giây.
- **Quỷ Thợ Lò:** quỷ đeo kính hàn, túi đồ nghề, súng hơi ngắn, cờ lê to. Màu phe: băng tay, khăn, túi. *Vá Lò (Patch Up):* mỗi 5 giây đồng minh yếu nhất trong 220 hồi 35 máu/giây trong 4 giây.
- **Quỷ Giáp Nồi Hơi:** quỷ khổng lồ trong bộ giáp nồi hơi tán đinh, mũ có ống khói, búa piston. Màu phe: dải ngang trên giáp, đai. *Giáp Tán Đinh (Riveted Boiler):* mỗi đòn trúng mất 30 sát thương.
- **Lò Luyện Biết Đi:** lò luyện khổng lồ trên bánh xích, cửa lò đỏ rực, ống khói nhả khói tím, một nòng pháo, quỷ thợ lò đứng trên. Màu phe: cờ, dải trên thân. *Vỏ Gang (Cast Hull):* mỗi đòn trúng mất 45 sát thương. *Xả Lò (Furnace Vent):* mỗi 6 giây phun hơi lò 170 phía trước, 90 sát thương và bỏng 20/giây trong 3 giây.

## 3. Nhà, súng/pháo và kỹ năng thời đại

| Thành phần | Thiết kế | Thông số |
|---|---|---|
| Nhà – **Lò Luyện Hồn** | Xưởng gạch đen mái răng cưa, ống khói cao nhả khói tím, cửa lò đỏ, bánh răng xương trên tường, cờ màu phe. Tầng thêm: sàn thép có lan can và đường ống. | Máu 6.554 |
| **Súng Quay Xích** (Chain Gatling) · mẫu turret_gatling | Súng quay tay nhiều nòng, băng đạn xích. | 1.150 vàng · 44 · 0,25 giây · tầm 600 |
| **Vòi Phun Lửa Lò** (Furnace Flamer) · mẫu turret_flame_projector | Bình lửa đồng có vòi phun lửa cam. | 1.500 vàng · 150/giây, nóng dần +25%/giây, tối đa +100% · tầm 420 |
| **Lựu Pháo Lò** (Furnace Howitzer) · mẫu turret_howitzer | Lựu pháo nòng dài, khói tím. | 1.900 vàng · 360 · 5 giây · tầm 920 · nổ lan 140 |
| Kỹ năng – **Bẫy Xích Hồn** (Soul Snare Traps) | 8 bẫy xích rơi thành dải 600 từ lính địch đầu hàng; lính địch giẫm lên thì bẫy sập: 520 sát thương, nổ lan 80, hất lùi 40. Bẫy không ai giẫm tắt sau 45 giây. | Hồi 95 giây · tốn 3.000 KN |

Nền chiến trường `soulFoundry`: dáng nhà máy của Thời 05 Hạ Giới, khói và lò tô màu Âm Phủ.
