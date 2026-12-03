# Hạ Giới · Thời 04 – Thuốc Súng (Age of Powder)

Trạng thái: **Concept v1**. Đã chốt hình khối, màu, tỷ lệ, chỉ số khởi điểm và kỹ năng cho 6 nhân vật, nhà, 3 súng/pháo và kỹ năng thời đại. Đã vẽ concept có khung xương và đưa vào game. Chưa phải sprite cuối.

Vị trí trong game: thời thứ tư trong 7 thời của Realm 01 – Hạ Giới (xem `docs/design/game_design.md`). Quy tắc phong cách chung (nét, đổ bóng, lớp màu phe, hướng nhìn, khung hình) giống Thời 01, xem `era01_primitive.md`.

- Concept art (SVG, tỷ lệ 2×): `docs/design/mortal_realm/art/era04/`
- Concept sheet chung cho các thời: `docs/design/mortal_realm/concept_sheet.html#era04`

## 1. Chủ đề

Thuốc súng, đồng thau và biển. Thời đại của súng hỏa mai, đại bác, pháo đài hình sao và những đoàn tàu buồm đi tìm đất mới. Trận đánh đầy khói trắng sau mỗi loạt đạn. Bản sắc riêng của thời này là **hoa gió la bàn**: hình ngôi sao tám cánh xuất hiện trên cờ, mặt trống, phù hiệu mũ, cờ trên Đại Pháo Rồng và cờ căn cứ.

Màu chủ đạo: áo khoác dạ màu phe với ve áo kem, khuy và đai đồng thau, mũ ba góc đen, khói súng xám trắng. Bước nhảy thị giác so với Thời 03: hết giáp sắt nặng nề, thay bằng đồng phục gọn và súng dài.

### Bảng màu Thời 04

| Nhóm | Sáng | Tối |
|---|---|---|
| Da người | `#E7A374` | `#C47F55` |
| Vải kem (ve áo, quần) | `#EFE6CF` | `#CFC2A2` |
| Đồng thau | `#C9A24A` (sáng `#E9CD7E`) | `#94722C` |
| Mũ và ủng đen | `#3A3533` | `#24201F` |
| Thép nòng súng | `#8F98A3` | `#5E6670` |
| Gỗ báng súng | `#A06C3E` | `#74492A` |
| Ngựa hạt dẻ | `#A4673E` | `#7A4A2A` |
| Khói thuốc súng | `#E6E4DE` | `#BDB9B0` |
| Lửa đầu nòng | `#FFE38A` | `#FF8A3D` |
| **Phe người chơi / đối phương** | `#2FB5A8` / `#D9483B` | `#1D7F77` / `#9C2B22` |

## 2. Sáu nhân vật

Chỉ số là **giá trị khởi điểm**, mạnh hơn Thời 03 khoảng 1,6–1,8 lần, giống các bước nhảy trước.

| ID | Tên | Vai trò | Lớp | Giá | HP | Sát thương | Phòng thủ | Tốc chạy | Tốc đánh | Tầm |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| `bayonet_infantry` | Bayonet Infantry · Lính Lưỡi Lê | Cận chiến tiền tuyến | Nhỏ | 340 | 750 | 84 | 36 | 48 | 1,0 | 42 |
| `musketeer` | Musketeer · Lính Hỏa Mai | Đánh xa | Nhỏ | 440 | 390 | 105 | 12 | 46 | 0,5 | 270 |
| `dragoon` | Dragoon · Kỵ Binh Súng Ngắn | Đột kích tốc độ | Vừa | 600 | 880 | 92 | 32 | 104 | 0,9 | 120 |
| `war_drummer` | War Drummer · Lính Đánh Trống | Hỗ trợ, tầm trung | Nhỏ | 500 | 440 | 34 | 16 | 44 | 0,7 | 140 |
| `grenadier` | Grenadier · Lính Lựu Đạn | Đỡ đòn hạng nặng | Lớn | 950 | 2550 | 86 | 72 | 30 | 0,6 | 44 |
| `great_bombard` | Great Bombard · Đại Pháo Rồng | **Siêu lính** | Siêu lính | 4400 | 7000 | 230 | 60 | 14 | 0,25 | 330 |

### Bayonet Infantry – Lính Lưỡi Lê
- **Tính cách:** Lính mới tuyển, sợ mà vẫn xông lên. Càng bị dồn vào đường cùng càng đánh dữ.
- **Silhouette:** Mũ ba góc, áo khoác màu phe có ve kem, súng hỏa mai gắn lưỡi lê chĩa thẳng về trước.
- **Vùng màu phe:** Áo khoác, nơ cài mũ.
- **Kỹ năng – Liều Mạng (Last Charge):** Khi máu dưới 40%, tốc đánh tăng 50%.

### Musketeer – Lính Hỏa Mai
- **Tính cách:** Xạ thủ già dặn, nạp đạn chậm rãi, bắn một phát là trúng.
- **Silhouette:** Mũ rộng vành có lông, áo choàng ngắn màu phe, súng hỏa mai dài trên giá chống, túi thuốc súng đeo chéo.
- **Vùng màu phe:** Áo choàng, lông mũ, dây đeo.
- **Kỹ năng – Phát Bắn Chí Mạng (Aimed Shot):** Mỗi phát thứ 3 gây 200% sát thương.
- Bắn rất chậm nhưng tầm xa nhất trong số lính thường của Hạ Giới tới nay. Mỗi phát bắn có chớp lửa đầu nòng và một cụm khói.

### Dragoon – Kỵ Binh Súng Ngắn
- **Tính cách:** Kỵ binh nóng nảy, thích phi sát mặt địch rồi bóp cò.
- **Silhouette:** Ngựa hạt dẻ, yên vải màu phe, mũ ba góc có lông, súng loe nòng (đạn ghém) giơ về trước.
- **Vùng màu phe:** Vải yên, áo khoác, lông mũ.
- **Kỹ năng – Đạn Ghém (Scattershot):** Mỗi phát thứ 2 là đạn ghém, đánh lan bán kính 60 quanh mục tiêu và hất lùi lính cỡ nhỏ 30.

### War Drummer – Lính Đánh Trống
- **Tính cách:** Cậu bé đánh trống của trung đoàn, không bao giờ để nhịp trống ngừng.
- **Silhouette:** Trống lớn đeo hông có mặt hoa gió la bàn, hai dùi trống luôn chuyển động, mũ cao.
- **Vùng màu phe:** Áo khoác, viền trống, dây đeo.
- **Kỹ năng – Trống Trận (War Drums):** Khi xuất hiện và mỗi 6 giây, đồng minh trong bán kính 200 được +30% tốc đánh trong 4 giây.
- Đòn đánh thường: một đợt sóng âm (dùng chung kiểu đạn sóng chuông của Thời 03).

### Grenadier – Lính Lựu Đạn
- **Tính cách:** Gã khổng lồ của đại đội, đội mũ cao, giắt lựu đạn khắp người.
- **Silhouette:** Mũ chóp cao bọc đồng, áo khoác dày, giáp ngực đồng, rìu chiến, túi lựu đạn bên hông.
- **Vùng màu phe:** Áo khoác, túi lựu đạn, chóp mũ.
- **Kỹ năng – Lựu Đạn (Grenade):** Mỗi 7 giây ném một quả lựu đạn vào lính địch đầu hàng trong 240 phía trước: 90 sát thương, nổ lan 70.

### Great Bombard – Đại Pháo Rồng (siêu lính)
- **Quy tắc siêu lính:** 4.400 Battle Gold, hồi triệu hồi 60 giây, mỗi phe tối đa 1 trên sân.
- **Tính cách:** Khẩu đại pháo đồng đúc hình đầu rồng, do hai pháo thủ vừa đẩy vừa bắn. Đứng xa, chậm, nhưng mỗi phát làm rung cả chiến trường.
- **Silhouette:** Nòng đồng dài có miệng hình đầu rồng, bệ gỗ hai bánh lớn, hai pháo thủ (một cầm que mồi lửa, một cầm thông nòng), cờ hoa gió trên bệ.
- **Vùng màu phe:** Cờ, áo pháo thủ, dải sơn trên bệ.
- **Kỹ năng:**
  - *Đạn Nổ (Explosive Shell):* mọi phát pháo nổ lan bán kính 90.
  - *Pháo Kích Dồn Dập (Barrage):* khi có địch trong tầm và sau đó mỗi 12 giây, bắn thêm 4 quả đạn vào 4 lính địch đầu hàng trong 520, mỗi quả 120 sát thương, nổ lan 60.

### Ghi chú triển khai kỹ năng

Số liệu chuẩn ở `assets/configs/skills.json`.

- **Liều Mạng:** kiểu kỹ năng mới `frenzy`. Tốc đánh tăng ngay khi máu xuống dưới ngưỡng và mất khi được hồi lên trên ngưỡng. Thời gian vung tay giữ nguyên nên đòn vẫn trúng đúng lúc.
- **Trống Trận:** hiệu ứng xung mới `rally` (tăng tốc đánh). Không cộng dồn, giữ mức cao hơn và làm mới thời gian, cộng chung với Liều Mạng.
- **Đạn Ghém, Đạn Nổ:** dùng cơ chế đánh lan có sẵn. Đánh vào nhà vẫn là đòn thường.
- **Lựu Đạn, Pháo Kích Dồn Dập:** kiểu loạt bắn (`volley`) nay có thêm nổ lan (`splashRadius`).
- **Phát Bắn Chí Mạng:** kiểu đòn thứ N có sẵn, chỉ nhân sát thương.

## 3. Nhà, súng/pháo và kỹ năng thời đại

Concept: `art/era04/base_ground.svg`, `base_floor.svg`, `turret_*.svg`. Số liệu chuẩn ở `assets/configs/turrets.json` và `abilities.json`.

| Thành phần | Thiết kế | Thông số khởi điểm |
|---|---|---|
| Nhà – **Thành Pháo** | Pháo đài gạch đỏ có mũi tường nhọn hình sao, ụ đất phía trước, lỗ châu mai có nòng đại bác, cột cờ hoa gió màu phe. Xây thêm tối đa 2 tầng gạch có sàn pháo bằng gỗ viền đồng. | Máu 4.096 · tầng 2: 200 vàng · tầng 3: 500 vàng |
| **Súng Bắn Loạt** (Organ Gun) | Giá gỗ có năm nòng súng ghép, bắn liên tục một mục tiêu. | 700 vàng · 46 sát thương · 0,5 giây/phát · tầm 560 |
| **Đại Bác Hải Quân** (Naval Cannon) | Đại bác gang trên bệ gỗ bánh nhỏ như trên tàu chiến. Đạn lăn xuyên một hàng lính. | 1.050 vàng · 190 sát thương · 3 giây/phát · tầm 700 · xuyên 3 mục tiêu |
| **Súng Cối** (Mortar) | Nòng ngắn miệng loe trên khối gỗ, bắn bom cầu vồng thật cao. Xa nhất, nổ lan rộng nhất. | 1.350 vàng · 250 sát thương · 5,5 giây/phát · tầm 840 · nổ lan 130 |
| Kỹ năng thời đại – **Hạm Đội Pháo Kích** (Broadside) | Chiến hạm ngoài khơi bắn một loạt mạn tàu: 10 quả đạn đại bác rơi thành dải từ lính địch đầu hàng lùi dần về phía căn cứ địch. | 250 sát thương mỗi quả · nổ lan 70 · hất lùi 30 · dải dài 640 · trong 2,5 giây · hồi 90 giây · tốn 1.800 KN mỗi lần |

## 4. Animation riêng của Thời 04

Các trạng thái chung (Idle, Walk, Attack, Hurt, Death) và quy tắc khung hình giống Thời 01. Trong game dùng animation cutout (`assets/configs/animations.json`):

| Nhân vật | Bộ animation | Ghi chú |
|---|---|---|
| Lính Lưỡi Lê | `biped_thrust` | Đâm lưỡi lê |
| Lính Hỏa Mai | `biped_musket` (mới) | Ngắm, giật báng súng, chớp lửa đầu nòng (bộ phận `flash` ẩn sẵn, chỉ hiện lúc bắn) |
| Kỵ Binh Súng Ngắn | `cavalry_gun` (mới, kế thừa `cavalry`) | Ngựa phi; đòn đánh là giật súng và chớp lửa |
| Lính Đánh Trống | `biped_drum` (mới) | Hai dùi trống gõ liên tục cả khi đứng lẫn khi đi |
| Lính Lựu Đạn | `biped_swing` | Bổ rìu |
| Đại Pháo Rồng | `bombard` (mới) | Bánh xe lăn; khi bắn nòng giật lùi và hất lên, bệ lùi lại, chớp lửa, pháo thủ né |

Mỗi phát súng và đại bác để lại một cụm khói thuốc súng ở đầu nòng; đạn đại bác và bom nổ bằng quầng lửa.

| Lớp | Khung trong game | Concept (2×) | Đơn vị |
|---|---|---|---|
| Nhỏ | 128×128 | 256×256 | Bayonet Infantry, Musketeer, War Drummer |
| Vừa | 160×128 | 320×256 | Dragoon |
| Lớn | 160×160 | 320×320 | Grenadier |
| Siêu lính | 320×256 | 640×512 | Great Bombard |

## 5. Nền chiến trường

Kiểu nền `harbor`: biển ở chân trời phía sau đồi, tàu buồm trôi chậm, hải đăng trên mỏm đá có chùm sáng quét, mòng biển bay ngang, khói súng mỏng lơ lửng.

## 6. Màn thử

Màn 4 **Vịnh Khói Súng** (`mortal_stage_era04_trial`): cả hai phe bắt đầu ở Thời 04, chiến trường dài 3.000, mỗi phe có 1.200 vàng khởi đầu (đủ khoảng 3,5 Lính Lưỡi Lê). Mức 175 vàng chung của luật trận chỉ hợp với giá lính Thời 01; khi chơi thử trên máy ảo với 175 vàng, hai phe gần 2 phút mới gọi được lính đầu tiên.

Ảnh kiểm tra trên máy ảo: `docs/screenshots/era04_base_harbor.png`, `era04_formation.png`, `era04_gunfire.png`.

## 7. Việc tiếp theo

1. Duyệt concept 6 nhân vật, nhà và súng/pháo.
2. ~~Cân bằng chỉ số Thời 01–04 sau khi chơi thử.~~ Xong cùng lượt cân bằng trọn trận 7 thời, xem `docs/ARCHITECTURE.md` mục 11.
3. ~~Thiết kế Thời 05 – Công Nghiệp.~~ Xong, xem `era05_industrial.md`.
