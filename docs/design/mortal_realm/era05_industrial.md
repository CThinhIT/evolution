# Hạ Giới · Thời 05 – Công Nghiệp (Age of Steam)

Trạng thái: **Concept v1**. Đã chốt hình khối, màu, tỷ lệ, chỉ số khởi điểm và kỹ năng cho 6 nhân vật, nhà, 3 súng/pháo và kỹ năng thời đại. Đã vẽ concept có khung xương và đưa vào game. Chưa phải sprite cuối.

Vị trí trong game: thời thứ năm trong 7 thời của Realm 01 – Hạ Giới (xem `docs/design/game_design.md`). Quy tắc phong cách chung (nét, đổ bóng, lớp màu phe, hướng nhìn, khung hình) giống Thời 01, xem `era01_primitive.md`.

- Concept art (SVG, tỷ lệ 2×): `docs/design/mortal_realm/art/era05/`
- Concept sheet chung cho các thời: `docs/design/mortal_realm/concept_sheet.html#era05`

## 1. Chủ đề

Máy hơi nước, sắt tán đinh và than đá. Thời đại của nhà máy, đường ray, súng trường nạp hậu và những cỗ xe bọc thép đầu tiên. Chiến trường mù hơi nước và muội than. Bản sắc riêng của thời này là **bánh răng đồng thau**: xuất hiện trên phù hiệu mũ, khóa thắt lưng, mặt giáp, cờ trên Thiết Giáp Hơi Nước và trên cổng căn cứ.

Màu chủ đạo: quân phục len kaki, mũ và giáp sắt xám, ống đồng đỏ, bánh răng đồng thau, hơi nước trắng. Màu phe nằm ở băng tay, khăn quàng, đai mũ và cờ. Bước nhảy thị giác so với Thời 04: hết áo khoác dạ và lông mũ, thay bằng kim loại, ống dẫn hơi và đinh tán.

### Bảng màu Thời 05

| Nhóm | Sáng | Tối |
|---|---|---|
| Da người | `#E7A374` | `#C47F55` |
| Len kaki (quân phục) | `#B8A77A` | `#8E7F55` |
| Sắt rèn | `#6E747C` | `#4A4F56` |
| Đồng đỏ (ống, nồi hơi) | `#C77B4A` | `#94532E` |
| Đồng thau (bánh răng) | `#C9A24A` (sáng `#E9CD7E`) | `#94722C` |
| Da thuộc | `#8E5B34` | `#6A4124` |
| Than, muội | `#3A3533` | `#24201F` |
| Hơi nước | `#EEF0F0` | `#C9CED2` |
| Lửa lò | `#FFB45A` | `#E0622A` |
| **Phe người chơi / đối phương** | `#2FB5A8` / `#D9483B` | `#1D7F77` / `#9C2B22` |

## 2. Sáu nhân vật

Chỉ số là **giá trị khởi điểm**, mạnh hơn Thời 04 khoảng 1,6–1,7 lần, giống các bước nhảy trước.

| ID | Tên | Vai trò | Lớp | Giá | HP | Sát thương | Phòng thủ | Tốc chạy | Tốc đánh | Tầm |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| `sapper` | Sapper · Lính Công Binh | Cận chiến tiền tuyến | Nhỏ | 560 | 1240 | 138 | 58 | 46 | 1,0 | 42 |
| `rifleman` | Rifleman · Lính Súng Trường | Đánh xa | Nhỏ | 720 | 640 | 172 | 20 | 46 | 0,55 | 300 |
| `steam_rider` | Steam Rider · Kỵ Sĩ Hơi Nước | Đột kích tốc độ | Vừa | 980 | 1460 | 150 | 52 | 108 | 0,9 | 46 |
| `field_medic` | Field Medic · Y Tá Chiến Trường | Hỗ trợ, tầm trung | Nhỏ | 820 | 720 | 56 | 26 | 44 | 0,7 | 150 |
| `steam_armor` | Steam Armor · Giáp Hơi Nước | Đỡ đòn hạng nặng | Lớn | 1580 | 4200 | 140 | 118 | 30 | 0,6 | 46 |
| `land_ironclad` | Land Ironclad · Thiết Giáp Hơi Nước | **Siêu lính** | Siêu lính | 7200 | 11500 | 340 | 96 | 16 | 0,3 | 300 |

### Sapper – Lính Công Binh
- **Tính cách:** Thợ đào hầm lì lợm. Đến đâu cũng đào hố, chất bao cát rồi bám trụ.
- **Silhouette:** Mũ sắt tròn có đai màu phe, áo kaki xắn tay, xẻng chiến có lưỡi sắt to, cuộn dây thừng và bao cát bên hông.
- **Vùng màu phe:** Đai mũ, băng tay, khăn quàng.
- **Kỹ năng – Đào Công Sự (Dig In):** Đứng yên 1,5 giây thì nhận ít hơn 25% sát thương, cho tới khi đi tiếp.

### Rifleman – Lính Súng Trường
- **Tính cách:** Xạ thủ kỷ luật, ngắm qua thước ngắm, bắn đều như máy.
- **Silhouette:** Mũ kepi có lưỡi trai, áo khoác kaki dài, súng trường nạp hậu có lưỡi lê gập, bao đạn đeo ngang bụng.
- **Vùng màu phe:** Đai mũ, cầu vai, dây đeo súng.
- **Kỹ năng – Đạn Xuyên (Piercing Round):** Mỗi phát thứ 3 xuyên qua mục tiêu, trúng thêm 2 lính đứng ngay sau.

### Steam Rider – Kỵ Sĩ Hơi Nước
- **Tính cách:** Kỵ sĩ liều lĩnh cưỡi ngựa sắt chạy bằng nồi hơi, luôn lao lên đầu tiên.
- **Silhouette:** Ngựa máy bằng sắt tán đinh, khớp chân piston, ống khói nhỏ trên lưng ngựa; kỵ sĩ đội mũ phi công có kính bảo hộ, cầm thương piston đầu đồng.
- **Vùng màu phe:** Vải yên, khăn quàng bay, cờ đuôi nheo trên thương.
- **Kỹ năng – Xung Hơi (Steam Ram):** Đòn đầu tiên mỗi khi lao vào trận gây 200% sát thương, hất lùi lính cỡ vừa trở xuống 50 và làm bỏng 12 sát thương/giây trong 3 giây. Nạp lại sau 3 giây không đánh.

### Field Medic – Y Tá Chiến Trường
- **Tính cách:** Y tá gan dạ chạy giữa làn đạn, túi thuốc không bao giờ rời tay.
- **Silhouette:** Mũ mềm có chữ thập, áo choàng trắng ngắn ngoài quân phục, túi thuốc da lớn bên hông, súng lục cỡ nhỏ.
- **Vùng màu phe:** Băng tay, chữ thập trên mũ và túi thuốc.
- **Kỹ năng – Thuốc Hồi Sức (Field Dressing):** Khi xuất hiện và mỗi 5 giây, đồng minh yếu nhất trong bán kính 220 hồi 35 HP mỗi giây trong 4 giây.
- Đòn đánh thường: một phát súng lục.

### Steam Armor – Giáp Hơi Nước
- **Tính cách:** Người lính trong bộ giáp sắt chạy bằng nồi hơi đeo sau lưng. Chậm, ồn, gần như không gì xuyên nổi.
- **Silhouette:** Thân giáp tròn tán đinh, mũ giáp có ô kính tròn, nồi hơi đồng đỏ và ống khói sau lưng, cánh tay phải là nắm đấm piston to.
- **Vùng màu phe:** Dải sơn trên ngực giáp, đèn kính mũ, khăn quàng.
- **Kỹ năng – Giáp Tán Đinh (Riveted Plate):** Mỗi đòn trúng mất thêm 30 sát thương sau phòng thủ (còn ít nhất 1). Rất mạnh trước đòn nhỏ, liên tục như súng máy, đạn ghém và lửa.

### Land Ironclad – Thiết Giáp Hơi Nước (siêu lính)
- **Quy tắc siêu lính:** 7.200 Battle Gold, hồi triệu hồi 65 giây, mỗi phe tối đa 1 trên sân.
- **Tính cách:** Cỗ xe bọc thép đời đầu, nồi hơi khổng lồ, ống khói phun than, tháp pháo xoay. Một tổ lái thò đầu khỏi nắp tháp chỉ huy.
- **Silhouette:** Thân xe sắt tán đinh, ba bánh lớn có gân, ống khói cao, tháp pháo nòng ngắn, ống xả hơi phía trước, cờ bánh răng trên nóc.
- **Vùng màu phe:** Dải sơn thân xe, cờ, mũ người lái.
- **Kỹ năng:**
  - *Vỏ Thép (Iron Hull):* mỗi đòn trúng mất thêm 45 sát thương sau phòng thủ (còn ít nhất 1).
  - *Xả Hơi Bỏng (Scalding Vent):* mỗi 6 giây, khi có địch trong 170 phía trước, phun hơi nóng: mọi lính địch trong vùng đó nhận 90 sát thương và bị bỏng 20 sát thương/giây trong 3 giây.

### Ghi chú triển khai kỹ năng

Số liệu chuẩn ở `assets/configs/skills.json`.

- **Đào Công Sự:** kiểu kỹ năng mới `entrench`. Đếm thời gian lính không đi (đứng chờ hoặc đang đánh); đủ `delay` giây thì bật thế thủ (`guard`) giảm `damageReduction`, mất ngay khi đi tiếp.
- **Giáp Tán Đinh, Vỏ Thép:** kiểu bị động mới `plating`. Trừ thẳng `amount` sát thương mỗi đòn sau phòng thủ, trước khiên. Áp cả lên cháy và bỏng.
- **Thuốc Hồi Sức:** hiệu ứng xung mới `regen` (hồi máu theo giây). Không cộng dồn, giữ mức cao hơn và làm mới thời gian.
- **Xả Hơi Bỏng:** kiểu kỹ năng mới `vent`. Nhắm như tia (`beam`) nhưng ngắn, gây sát thương rồi làm bỏng; hiệu ứng là một đám hơi trắng.
- **Đạn Xuyên, Xung Hơi:** dùng kiểu đòn đánh có sẵn (đòn thứ N xuyên mục tiêu; đòn mở màn có hất lùi và cháy).

## 3. Nhà, súng/pháo và kỹ năng thời đại

Concept: `art/era05/base_ground.svg`, `base_floor.svg`, `turret_*.svg`. Số liệu chuẩn ở `assets/configs/turrets.json` và `abilities.json`.

| Thành phần | Thiết kế | Thông số khởi điểm |
|---|---|---|
| Nhà – **Xưởng Thép** | Xưởng gạch bọc sắt tán đinh, hai ống khói cao, bánh răng đồng thau lớn trên tường có tâm màu phe, cổng sắt kéo ngang, sàn thép có lan can. Xây thêm tối đa 2 tầng sắt có cửa sổ tròn và ống dẫn hơi. | Máu 6.554 · tầng 2: 200 vàng · tầng 3: 500 vàng |
| **Súng Quay Tay** (Gatling) | Chùm sáu nòng xoay quanh trục, có tay quay và hộp đạn trên đỉnh. Bắn liên tục một mục tiêu. | 1.150 vàng · 44 sát thương · 0,25 giây/phát · tầm 600 |
| **Súng Phun Lửa** (Flame Projector) | Bình nhiên liệu đồng đỏ trên bệ sắt, vòi phun dài. Luồng lửa liên tục, nóng dần khi giữ một mục tiêu. | 1.500 vàng · 150 sát thương/giây · tầm 420 · nóng thêm 25%/giây, tối đa +100% |
| **Lựu Pháo** (Howitzer) | Pháo nòng ngắn trên bệ thép có lá chắn, bắn đạn nhọn cầu vồng. Xa nhất, nổ lan rộng nhất. | 1.900 vàng · 360 sát thương · 5 giây/phát · tầm 920 · nổ lan 140 |
| Kỹ năng thời đại – **Trận Địa Mìn** (Minefield) | Công binh rải nhanh 8 quả mìn thành dải từ lính địch đầu hàng lùi về phía căn cứ địch. Mìn nằm chờ; lính địch giẫm lên thì nổ. | 520 sát thương mỗi quả · nổ lan 80 · hất lùi 40 · dải dài 600 · mìn tồn tại 45 giây · hồi 95 giây · tốn 3.000 KN mỗi lần |

## 4. Animation riêng của Thời 05

Các trạng thái chung (Idle, Walk, Attack, Hurt, Death) và quy tắc khung hình giống Thời 01. Trong game dùng animation cutout (`assets/configs/animations.json`), cộng với lớp chuyển động thứ cấp (lò xo cho đầu, ống khói, túi thuốc, cờ).

| Nhân vật | Bộ animation | Ghi chú |
|---|---|---|
| Lính Công Binh | `biped_swing` | Bổ xẻng |
| Lính Súng Trường | `biped_musket` | Ngắm, giật báng, chớp lửa đầu nòng |
| Kỵ Sĩ Hơi Nước | `cavalry` | Ngựa máy phi; đâm thương piston; ống khói trên lưng ngựa đung đưa |
| Y Tá Chiến Trường | `biped_musket` | Súng lục; túi thuốc đung đưa |
| Giáp Hơi Nước | `biped_thrust` | Nắm đấm piston thụt ra; ống khói sau lưng đung đưa |
| Thiết Giáp Hơi Nước | `ironclad` (mới) | Ba bánh lăn, thân xe rung; khi bắn tháp pháo giật lùi, chớp lửa; người lái thụt vào nắp |

Mỗi phát súng trường, súng lục, súng máy và lựu pháo để lại một cụm khói ở đầu nòng. Đạn lựu pháo là kiểu đạn nhọn mới (`shell`) nổ bằng quầng lửa. Súng Phun Lửa dùng kiểu tia mới (`flame`): luồng lửa cam rung rinh thay cho tia sáng vàng.

| Lớp | Khung trong game | Concept (2×) | Đơn vị |
|---|---|---|---|
| Nhỏ | 128×128 | 256×256 | Sapper, Rifleman, Field Medic |
| Vừa | 160×128 | 320×256 | Steam Rider |
| Lớn | 160×160 | 320×320 | Steam Armor |
| Siêu lính | 320×256 | 640×512 | Land Ironclad |

## 5. Nền chiến trường

Kiểu nền `foundry`: trời vàng xám mù hơi; xa xa là các nhà máy với ống khói cao phun khói cuồn cuộn và cửa sổ lò sáng; một đoàn tàu hơi nước chạy ngang trên cầu cạn, nhả khói; muội than bay lững lờ.

## 6. Màn thử

Màn 5 **Đồi Ống Khói** (`mortal_stage_era05_trial`): cả hai phe bắt đầu ở Thời 05, chiến trường dài 3.200, mỗi phe có 2.000 vàng khởi đầu (đủ khoảng 3,5 Lính Công Binh).

Ảnh kiểm tra trên máy ảo: `docs/screenshots/era05_base_foundry.png`, `era05_army_turrets.png`, `era05_front.png`, `era05_minefield.png`.

## 7. Việc tiếp theo

1. Duyệt concept 6 nhân vật, nhà và súng/pháo.
2. ~~Cân bằng chỉ số Thời 01–05 sau khi chơi thử.~~ Xong cùng lượt cân bằng trọn trận 7 thời, xem `docs/ARCHITECTURE.md` mục 11.
3. ~~Thiết kế Thời 06 – Hiện Đại.~~ Xong, xem `era06_modern.md`.
