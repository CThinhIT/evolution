# Hạ Giới · Thời 06 – Hiện Đại (Age of Armor)

Trạng thái: **Concept v1**. Đã chốt hình khối, màu, tỷ lệ, chỉ số khởi điểm và kỹ năng cho 6 nhân vật, nhà, 3 súng/pháo và kỹ năng thời đại. Đã vẽ concept có khung xương và đưa vào game. Chưa phải sprite cuối.

Vị trí trong game: thời thứ sáu trong 7 thời của Realm 01 – Hạ Giới (xem `docs/design/game_design.md`). Quy tắc phong cách chung (nét, đổ bóng, lớp màu phe, hướng nhìn, khung hình) giống Thời 01, xem `era01_primitive.md`.

- Concept art (SVG, tỷ lệ 2×): `docs/design/mortal_realm/art/era06/`
- Concept sheet chung cho các thời: `docs/design/mortal_realm/concept_sheet.html#era06`

## 1. Chủ đề

Bê tông, thép sơn ô liu và động cơ đốt trong. Đây là thời của bộ binh đội mũ sắt, xe tăng bánh xích, xe trinh sát và trực thăng. Chiến trường là vùng ngoại ô thành phố, sau lưng có những dãy nhà cao tầng mờ trong khói bụi.

Bản sắc riêng của thời này là **ba vạch chữ V (chevron)**. Ba vạch này được kẻ sơn bằng màu phe trên mũ sắt, khiên, thân xe, đuôi trực thăng và cửa hầm căn cứ.

Màu chủ đạo:
- Quân phục ô liu, rằn ri nâu lá.
- Xe sơn ô liu xỉn, kim loại tối, kính xanh nhạt.
- Màu phe nằm ở các vạch chevron, băng tay và cờ ăng-ten.

Bước nhảy thị giác so với Thời 05: hết đồng thau, ống khói và đinh tán. Thay vào đó là mặt phẳng sơn mờ, góc vát, bánh xích, ăng-ten và cánh quạt.

### Bảng màu Thời 06

| Nhóm | Sáng | Tối |
|---|---|---|
| Da người | `#E7A374` | `#C47F55` |
| Quân phục ô liu | `#7C8A5A` | `#5A6640` |
| Rằn ri nâu lá | `#A39A6B` | `#4E5A38` |
| Sơn xe ô liu | `#6F7A4E` | `#4F5838` |
| Kim loại tối | `#4A4F56` | `#2F3338` |
| Kevlar, cao su | `#3A3D40` | `#232527` |
| Bê tông | `#B9B4A8` | `#8F8A7E` |
| Kính, đèn | `#9FD3E6` | `#5FA8C4` |
| Lửa đầu nòng | `#FFE38A` | `#FF8A3D` |
| **Phe người chơi / đối phương** | `#2FB5A8` / `#D9483B` | `#1D7F77` / `#9C2B22` |

## 2. Sáu nhân vật

Chỉ số là **giá trị khởi điểm**, mạnh hơn Thời 05 khoảng 1,6–1,7 lần, giống các bước nhảy trước.

| ID | Tên | Vai trò | Lớp | Giá | HP | Sát thương | Phòng thủ | Tốc chạy | Tốc đánh | Tầm |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| `shield_trooper` | Shield Trooper · Lính Khiên Chống Đạn | Cận chiến tiền tuyến | Nhỏ | 920 | 2050 | 228 | 96 | 46 | 1,0 | 44 |
| `machine_gunner` | Machine Gunner · Lính Súng Máy | Đánh xa | Nhỏ | 1180 | 1060 | 74 | 33 | 44 | 2,0 | 290 |
| `scout_jeep` | Scout Jeep · Xe Trinh Sát | Đột kích tốc độ | Vừa | 1620 | 2400 | 150 | 86 | 112 | 1,4 | 130 |
| `radio_operator` | Radio Operator · Lính Thông Tin | Hỗ trợ, tầm trung | Nhỏ | 1350 | 1190 | 92 | 43 | 44 | 0,7 | 220 |
| `battle_tank` | Battle Tank · Xe Tăng | Đỡ đòn hạng nặng | Lớn | 2620 | 6900 | 300 | 190 | 30 | 0,45 | 150 |
| `gunship` | Gunship · Trực Thăng Vũ Trang | **Siêu lính** | Siêu lính | 11800 | 18800 | 260 | 150 | 34 | 0,6 | 330 |

### Shield Trooper – Lính Khiên Chống Đạn
- **Tính cách:** Lính xung kích đi đầu đội hình, nép sau tấm khiên lớn rồi tiến từng bước.
- **Silhouette:** Mũ sắt có kính che mặt, áo giáp kevlar, khiên chữ nhật cao gần bằng người có ô kính nhìn và ba vạch chevron, dùi cui ngắn.
- **Vùng màu phe:** Chevron trên khiên, băng tay, viền mũ.
- **Kỹ năng – Lựu Đạn Choáng (Flashbang):** Cứ đòn thứ 4 thì ném một quả lựu đạn choáng. Mọi lính địch trong bán kính 70 quanh mục tiêu bị choáng 1 giây.

### Machine Gunner – Lính Súng Máy
- **Tính cách:** Xạ thủ to con, kê súng máy bên hông, bắn từng tràng không dứt.
- **Silhouette:**
  - Mũ sắt bọc vải rằn ri, áo ô liu.
  - Súng máy nòng dài có chân chống gập và hộp đạn bên hông.
  - Dây đạn vắt qua vai.
- **Vùng màu phe:** Băng tay, dải vải trên mũ, dây đeo súng.
- **Kỹ năng – Hỏa Lực Áp Chế (Suppressive Fire):** Mỗi phát trúng làm mục tiêu đánh chậm 25% trong 1,5 giây. Hiệu ứng không cộng dồn mà chỉ làm mới thời gian.

### Scout Jeep – Xe Trinh Sát
- **Tính cách:** Tổ trinh sát hai người, một lái và một xạ thủ đứng sau súng máy trên giá xoay. Họ lao lên rất nhanh.
- **Silhouette:**
  - Xe mui trần thấp, hai bánh lớn, cản trước có tời.
  - Súng máy trên giá xoay ở giữa xe.
  - Ăng-ten roi ở đuôi xe có cờ nhỏ màu phe.
- **Vùng màu phe:** Chevron trên nắp ca-pô, cờ ăng-ten, khăn của xạ thủ.
- **Kỹ năng – Lướt Bắn (Strafing Run):**
  - Tràng đạn đầu tiên mỗi khi lao vào trận gây 200% sát thương.
  - Tràng đạn đó xuyên trúng thêm 2 lính đứng ngay sau mục tiêu.
  - Kỹ năng nạp lại sau 3 giây không đánh.

### Radio Operator – Lính Thông Tin
- **Tính cách:** Lính liên lạc điềm tĩnh, một tay cầm ống nghe, một tay cầm súng ngắn nòng gập. Anh ta gọi pháo binh từ xa xuống đầu địch.
- **Silhouette:**
  - Mũ mềm vành tròn, áo ô liu.
  - Máy bộ đàm lớn đeo sau lưng, ăng-ten roi dài đung đưa.
  - Ống nghe trên tay, súng trường ngắn.
- **Vùng màu phe:** Băng tay, cờ nhỏ trên đầu ăng-ten, vạch trên máy bộ đàm.
- **Kỹ năng – Gọi Pháo Binh (Call Artillery):**
  - Mỗi 9 giây, khi có địch trong khoảng 560 phía trước, anh ta đánh dấu chỗ địch đứng dày nhất bằng một cột khói đỏ.
  - Khoảng 1,4 giây sau, 3 quả đạn pháo rơi xuống quanh chỗ đó. Mỗi quả gây 120 sát thương trong bán kính 70.
  - Pháo đã gọi thì vẫn rơi dù người gọi gục trước.
- Đòn đánh thường: một phát súng trường ngắn.

### Battle Tank – Xe Tăng
- **Tính cách:** Xe tăng hạng trung, chậm mà chắc. Pháo chính bắn đạn nổ ở cự ly gần.
- **Silhouette:**
  - Thân xe vát góc, dải xích dài với năm bánh chịu lực.
  - Tháp pháo dẹt, nòng dài có ống hãm giật.
  - Trưởng xe thò nửa người khỏi nắp, ăng-ten roi ở sau tháp.
  - Ống phóng lựu đạn khói hai bên tháp.
- **Vùng màu phe:** Chevron trên tháp pháo, dải sơn hông xe, cờ ăng-ten.
- **Kỹ năng – Màn Khói (Smoke Screen):**
  - Khi máu xuống dưới 70%, xe phóng lựu đạn khói.
  - Trong 5 giây, xe và mọi đồng minh trong bán kính 180 nhận ít hơn 40% sát thương từ đòn đánh xa.
  - Kỹ năng hồi 15 giây.

### Gunship – Trực Thăng Vũ Trang (siêu lính)
- **Quy tắc siêu lính:** 11.800 Battle Gold, hồi triệu hồi 70 giây, mỗi phe tối đa 1 trên sân.
- **Tính cách:** Trực thăng tấn công hai chỗ ngồi, lượn ngay trên đầu trận. Súng tự động dưới mũi xả liên tục, giá rốc-két hai bên cánh phụ thỉnh thoảng phóng cả loạt.
- **Silhouette:**
  - Thân hẹp, buồng lái kính hai tầng.
  - Cánh phụ ngắn treo ống rốc-két.
  - Cánh quạt chính quay mờ, đuôi dài có cánh quạt đuôi.
  - Càng trượt bên dưới, bóng đổ tròn trên mặt đất.
- **Vùng màu phe:** Chevron trên đuôi, dải sơn thân, đầu rốc-két.
- **Kỹ năng:**
  - *Bay Lượn (Hover):*
    - Đòn không phải đạn bay chỉ gây 50% sát thương. Gồm cận chiến, hơi nóng, lửa cháy và các đòn quét ngang.
    - Không bị hất lùi.
    - Mìn không nổ khi nó bay qua.
  - *Loạt Rốc-két (Rocket Salvo):* mỗi 7 giây, phóng 4 rốc-két vào 4 lính địch gần nhất trong tầm 380. Mỗi quả gây 170 sát thương và nổ lan 50.

### Ghi chú triển khai kỹ năng

Số liệu chuẩn ở `assets/configs/skills.json`.

- **Lựu Đạn Choáng:** dùng kiểu đòn đánh có sẵn (đòn thứ N, nổ lan, choáng). Quả lựu đạn là kiểu đạn mới `flashbang`, nổ thành chớp trắng.
- **Hỏa Lực Áp Chế:** thêm trường mới cho kiểu đòn đánh: `suppress` (tỷ lệ giảm tốc đánh) và `suppressSeconds`. Đặt `every: 1` thì phát nào cũng áp chế. Trạng thái mới "bị áp chế" trừ thẳng vào tốc đánh, nhưng tốc đánh không xuống dưới 20%. Lính bị áp chế có mấy vệt đạn xám vụt qua trên đầu.
- **Lướt Bắn:** dùng kiểu đòn mở màn có sẵn (nạp lại, nhân sát thương, xuyên thêm mục tiêu).
- **Gọi Pháo Binh:** kiểu kỹ năng mới `artillery`.
  - Trường: `interval`, `range`, `count`, `damage`, `radius`, `delay`.
  - Chọn lính địch có nhiều đồng đội đứng quanh nhất. Nếu bằng nhau thì chọn lính đứng trước.
  - Đạn rơi từ trời theo kiểu đạn `shell`.
- **Màn Khói:** kiểu kỹ năng mới `smokeScreen`.
  - Trường: `hpThreshold`, `radius`, `amount`, `duration`, `cooldown`.
  - Trạng thái mới "trong khói" giảm sát thương đòn xa. Nếu bị phủ nhiều lần thì giữ mức cao hơn và làm mới thời gian.
- **Bay Lượn:** kiểu bị động mới `airborne`. `damageReduction` là phần sát thương bị bớt với mọi đòn không phải đạn bay.
- **Loạt Rốc-két:** dùng kiểu `volley` có sẵn, với kiểu đạn mới `missile` (rốc-két có lửa đuôi và vệt khói) và nổ lan.

## 3. Nhà, súng/pháo và kỹ năng thời đại

Concept: `art/era06/base_ground.svg`, `base_floor.svg`, `turret_*.svg`. Số liệu chuẩn ở `assets/configs/turrets.json` và `abilities.json`.

| Thành phần | Thiết kế | Thông số khởi điểm |
|---|---|---|
| Nhà – **Căn Cứ Bê Tông** | Hầm chỉ huy bê tông tường vát, có lỗ châu mai, bao cát và cửa thép chống nổ mang ba vạch màu phe. Trên nóc có chảo radar và cột ăng-ten treo cờ. Xây thêm tối đa 2 tầng bê tông có khe bắn và bao cát. | Máu 10.486 · tầng 2: 200 vàng · tầng 3: 500 vàng |
| **Pháo Tự Động** (Autocannon) | Pháo nòng đôi cỡ nhỏ trên bệ xoay, có hộp đạn và lá chắn vát. Đạn xuyên giáp trúng mục tiêu và thêm 1 lính ngay sau. | 1.900 vàng · 80 sát thương · 0,3 giây/phát · tầm 650 · xuyên 2 lính |
| **Giàn Rốc-két** (Rocket Battery) | Hộp phóng 8 ống trên bệ nghiêng. Mỗi loạt phóng 4 rốc-két vào 4 lính địch gần nhất trong tầm. | 2.500 vàng · 4 × 150 sát thương · nổ lan 55 · 4,5 giây/loạt · tầm 820 |
| **Tên Lửa Chống Tăng** (Guided Missile) | Bệ phóng ống dài có kính ngắm quang học. Tên lửa bay chậm, kéo vệt khói, trúng là xuyên giáp. | 3.100 vàng · 640 sát thương bỏ qua phòng thủ · 6 giây/phát · tầm 1.000 |
| Kỹ năng thời đại – **Đổ Bộ Đường Không** (Airborne Drop) | Một máy bay vận tải bay ngang chiến trường và thả 6 Lính Súng Máy bằng dù (trị giá 7.080 vàng), ngay sau lính đi đầu của phe mình. Nếu chưa có lính thì thả cách căn cứ khoảng 30% chiến trường, nhưng luôn ở phía sau lính địch đi đầu. Lính dù là lính thật, không tốn vàng. Khi đang lơ lửng thì họ chưa đánh được. | 6 lính · hồi 100 giây · tốn 4.800 KN mỗi lần · không dùng được khi quân đã đủ số tối đa |

Ghi chú triển khai:
- **Pháo Tự Động:** dùng kiểu `pierce` có sẵn.
- **Giàn Rốc-két:** kiểu bắn mới `salvo`, với trường `salvoCount`. Mỗi quả nhắm một lính địch khác nhau, từ lính đi đầu trở về sau. Nếu chỉ có ít lính thì các quả còn lại quay vòng bắn lại từ lính đi đầu.
- **Tên Lửa Chống Tăng:** thêm trường mới `armorPierce` cho súng/pháo.
- **Đổ Bộ Đường Không:** kiểu kỹ năng thời đại mới `airdrop`.
  - Trường: `unitId` (lính được thả, phải thuộc cùng thời và không phải siêu lính), `count`, `speed` (tốc độ máy bay).
  - Không đủ chỗ cho cả 4 lính thì thả bao nhiêu được bấy nhiêu.
  - Lính dù không tính vào số lính đã gọi.

## 4. Animation riêng của Thời 06

Các trạng thái chung (Idle, Walk, Attack, Hurt, Death) và quy tắc khung hình giống Thời 01. Trong game dùng animation cutout (`assets/configs/animations.json`). Thêm vào đó là lớp chuyển động thứ cấp: lò xo cho đầu, ăng-ten roi và cờ.

| Nhân vật | Bộ animation | Ghi chú |
|---|---|---|
| Lính Khiên Chống Đạn | `biped_shield` | Đẩy khiên, vụt dùi cui |
| Lính Súng Máy | `biped_musket` | Bắn tràng nhanh, có chớp lửa đầu nòng |
| Xe Trinh Sát | `jeep` (mới) | Hai bánh lăn, thân xe nảy. Khi bắn thì súng giật và xạ thủ rung. Ăng-ten đung đưa |
| Lính Thông Tin | `biped_musket` | Ăng-ten roi sau lưng đung đưa theo bước chân |
| Xe Tăng | `tank` (mới) | Năm bánh lăn, thân xe chòng chành. Khi bắn thì nòng giật sâu, cả xe lùi nhẹ. Ăng-ten đung đưa |
| Trực Thăng Vũ Trang | `gunship` (mới) | Cánh quạt chính nhấp nháy như đang quay, cánh quạt đuôi quay tròn. Thân trực thăng nhấp nhô. Khi đi thì chúi mũi, khi bắn thì súng dưới mũi giật. Lúc gục thì rơi chéo xuống đất |

- Mỗi phát súng máy, súng trường, pháo xe tăng và pháo tự động để lại một cụm khói ở đầu nòng.
- Rốc-két và tên lửa là kiểu đạn mới `missile`, kéo theo vệt khói và nổ bằng quầng lửa.
- Khi rơi, lính dù treo dưới một chiếc dù màu phe lắc nhẹ. Chạm đất thì dù xẹp xuống và bụi tung lên.

| Lớp | Khung trong game | Concept (2×) | Đơn vị |
|---|---|---|---|
| Nhỏ | 128×128 | 256×256 | Shield Trooper, Machine Gunner, Radio Operator |
| Vừa | 160×128 | 320×256 | Scout Jeep |
| Lớn | 160×160 | 320×320 | Battle Tank |
| Siêu lính | 320×256 | 640×512 | Gunship |

## 5. Nền chiến trường

Kiểu nền `city`:
- Trời xanh nhạt pha khói bụi.
- Xa xa là hai lớp nhà cao tầng. Cửa sổ sáng lấp lánh, nóc nhà có đèn đỏ hàng không nhấp nháy.
- Một tháp truyền hình cao có đèn đỏ trên đỉnh.
- Một chiếc phản lực kéo vệt khói trắng chầm chậm qua bầu trời.
- Bụi bê tông bay lững lờ.

## 6. Màn thử

Màn 6 **Ngoại Ô Bê Tông** (`mortal_stage_era06_trial`):
- Cả hai phe bắt đầu ở Thời 06.
- Chiến trường dài 3.400.
- Mỗi phe có 3.200 vàng khởi đầu, đủ khoảng 3,5 Lính Khiên Chống Đạn.

Ảnh kiểm tra trên máy ảo: `docs/screenshots/era06_base_city.png` (nhà 3 tầng, đủ 3 súng/pháo, nền thành phố), `era06_front.png` (màn khói, cột khói đỏ gọi pháo), `era06_enemy_side.png` (phe đối phương), `era06_airdrop.png` (lính dù đang rơi), `era06_paratroopers_landed.png`.

## 7. Việc tiếp theo

1. Duyệt concept 6 nhân vật, nhà và súng/pháo.
2. ~~Cân bằng chỉ số Thời 01–06 sau khi chơi thử.~~ Xong cùng lượt cân bằng trọn trận 7 thời, xem `docs/ARCHITECTURE.md` mục 11.
3. ~~Thiết kế Thời 07 – Tương Lai.~~ Xong, xem `era07_future.md`.
