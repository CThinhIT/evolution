# Hạ Giới · Thời 07 – Tương Lai (Age of Machines)

Trạng thái: **Concept v1**. Đã chốt hình khối, màu, tỷ lệ, chỉ số khởi điểm và kỹ năng cho 6 nhân vật, nhà, 3 súng/pháo và kỹ năng thời đại. Đã vẽ concept có khung xương và đưa vào game. Chưa phải sprite cuối.

Vị trí trong game: thời thứ bảy, cũng là **thời cuối** của Realm 01 – Hạ Giới (xem `docs/design/game_design.md`). Ở thời này không tiến hóa tiếp được nữa. Quy tắc phong cách chung (nét, đổ bóng, lớp màu phe, hướng nhìn, khung hình) giống Thời 01, xem `era01_primitive.md`.

- Concept art (SVG, tỷ lệ 2×): `docs/design/mortal_realm/art/era07/`
- Concept sheet chung cho các thời: `docs/design/mortal_realm/concept_sheet.html#era07`

## 1. Chủ đề

Rô-bốt, drone và vũ khí năng lượng. Giáp gốm trắng, khung than chì, đường phát sáng màu tím năng lượng. Chiến trường là rìa một siêu đô thị với những tòa tháp mảnh có dải sáng. Trên cao có đường bay cho xe lơ lửng, và một thang máy vũ trụ vươn lên trời.

Bản sắc riêng của thời này là **ô lục giác**:
- Lục giác màu phe nằm trên ngực giáp, khiên, cờ hiệu, thân xe và mặt nhà.
- Lõi năng lượng hình lục giác phát sáng tím.

Màu năng lượng là **tím**, không dùng xanh lơ, để không lẫn với màu phe người chơi (xanh ngọc). Bước nhảy thị giác so với Thời 06: hết ô liu, rằn ri và kim loại sơn mờ. Thay vào đó là bề mặt trắng bóng, khớp nối than chì, đèn tím và lá chắn năng lượng.

### Bảng màu Thời 07

| Nhóm | Sáng | Tối |
|---|---|---|
| Da người (phi công) | `#E7A374` | `#C47F55` |
| Giáp gốm trắng | `#E6EAEE` | `#B4BDC6` |
| Than chì | `#3B4250` | `#262B35` |
| Kim loại chrome | `#C9D3DC` | `#8E99A6` |
| Năng lượng tím | `#A77BFF` | `#6E46D9` |
| Lõi sáng | `#F2ECFF` | `#D2C2FF` |
| Kính tối | `#2E2A4A` | `#1C1930` |
| **Phe người chơi / đối phương** | `#2FB5A8` / `#D9483B` | `#1D7F77` / `#9C2B22` |

## 2. Sáu nhân vật

Chỉ số là **giá trị khởi điểm**, mạnh hơn Thời 06 khoảng 1,6 lần, giống các bước nhảy trước.

| ID | Tên | Vai trò | Lớp | Giá | HP | Sát thương | Phòng thủ | Tốc chạy | Tốc đánh | Tầm |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| `plasma_droid` | Plasma Droid · Rô-bốt Kiếm Plasma | Cận chiến tiền tuyến | Nhỏ | 1480 | 3300 | 365 | 150 | 50 | 1,0 | 46 |
| `laser_trooper` | Laser Trooper · Lính Súng Laser | Đánh xa | Nhỏ | 1880 | 1700 | 200 | 52 | 46 | 1,2 | 320 |
| `hover_bike` | Hover Bike · Mô Tô Phản Lực | Đột kích tốc độ | Vừa | 2600 | 3850 | 250 | 140 | 125 | 1,1 | 50 |
| `repair_drone` | Repair Drone · Drone Sửa Chữa | Hỗ trợ, tầm trung | Nhỏ | 2150 | 1900 | 90 | 70 | 48 | 0,8 | 240 |
| `mech_walker` | Mech Walker · Cỗ Máy Bộ Chiến | Đỡ đòn hạng nặng | Lớn | 4200 | 11000 | 470 | 300 | 30 | 0,45 | 160 |
| `quantum_titan` | Quantum Titan · Titan Lượng Tử | **Siêu lính** | Siêu lính | 18800 | 30000 | 420 | 240 | 20 | 0,5 | 340 |

### Plasma Droid – Rô-bốt Kiếm Plasma
- **Tính cách:** Rô-bốt xung kích không biết sợ, lao vào hàng đầu với lưỡi kiếm năng lượng.
- **Silhouette:**
  - Đầu tròn có một khe mắt tím.
  - Thân gốm trắng có lục giác màu phe trên ngực, khớp tay chân than chì.
  - Lưỡi kiếm plasma tím phát sáng.
- **Vùng màu phe:** Lục giác ngực, sọc vai, dải trên đầu.
- **Kỹ năng – Lá Chắn Năng Lượng (Energy Barrier):** Mang một lớp khiên năng lượng 400. Không bị trúng đòn trong 3 giây thì khiên nạp lại đầy.

### Laser Trooper – Lính Súng Laser
- **Tính cách:** Xạ thủ bình tĩnh trong bộ giáp trắng, ngắm qua kính mũ phát sáng.
- **Silhouette:** Mũ kín có kính tím, giáp vai, súng laser dài có cuộn năng lượng phát sáng ở thân.
- **Vùng màu phe:** Lục giác trên vai, sọc mũ, dây súng.
- **Kỹ năng – Khóa Mục Tiêu (Target Lock):** Mỗi phát thứ 3 khóa mục tiêu. Trong 4 giây, mục tiêu nhận thêm 20% sát thương từ mọi nguồn. Khóa nhiều lần không cộng dồn mà chỉ làm mới thời gian.

### Hover Bike – Mô Tô Phản Lực
- **Tính cách:** Tay lái liều lĩnh trên chiếc mô tô bay sát mặt đất, cầm thương điện lao thẳng vào địch.
- **Silhouette:** Thân xe thuôn trắng không bánh, hai cụm phản lực tím ở dưới, người lái cúi rạp, thương điện dài.
- **Vùng màu phe:** Sọc thân xe, lục giác trên mũi, khăn của người lái.
- **Kỹ năng – Xung EMP (EMP Strike):**
  - Đòn đầu tiên mỗi khi lao vào trận gây 180% sát thương.
  - Mục tiêu bị nhiễu 3 giây: kỹ năng của nó ngừng hoạt động.
  - Kỹ năng nạp lại sau 3 giây không đánh.

### Repair Drone – Drone Sửa Chữa
- **Tính cách:** Drone nhỏ lơ lửng sau hàng quân, phun hạt nano vá lành đồng đội.
- **Silhouette:** Thân tròn dẹt, vòng phản trọng lực tím bên dưới, một mắt cảm biến, tay kẹp sửa chữa có đầu bắn tia.
- **Vùng màu phe:** Vòng quanh thân, lục giác bên hông.
- **Kỹ năng – Sửa Chữa Nano (Nano Repair):** Khi xuất hiện và mỗi 6 giây, mọi đồng minh bị thương trong bán kính 200 hồi 30 HP mỗi giây trong 3 giây.
- Đòn đánh thường: một tia laser ngắn.

### Mech Walker – Cỗ Máy Bộ Chiến
- **Tính cách:** Cỗ máy hai chân nặng nề có buồng lái kính, mỗi bước làm rung đất.
- **Silhouette:**
  - Chân gập ngược kiểu chim.
  - Thân hộp có buồng lái kính tím.
  - Tay phải là pháo plasma nòng đôi, tay trái là máy phát lá chắn.
- **Vùng màu phe:** Lục giác trên thân, sọc chân, đèn hiệu.
- **Kỹ năng – Lá Chắn Phản Xạ (Deflector):** 30% sát thương mỗi đòn xa trúng nó dội ngược lại lính đã bắn, bỏ qua phòng thủ. Đòn của súng/pháo không bị dội lại. Khi bị nhiễu thì lá chắn tắt.

### Quantum Titan – Titan Lượng Tử (siêu lính)
- **Quy tắc siêu lính:** 18.800 Battle Gold, hồi triệu hồi 75 giây, mỗi phe tối đa 1 trên sân.
- **Tính cách:** Người máy khổng lồ cao như tòa nhà, lõi lượng tử tím đập như tim, cánh tay phải là khẩu pháo plasma.
- **Silhouette:**
  - Đầu nhỏ có khe mắt và ăng-ten đôi.
  - Vai lớn bọc giáp lục giác, lõi tím giữa ngực.
  - Pháo plasma ở tay phải, lá chắn ở tay trái, chân to có đế từ.
- **Vùng màu phe:** Lục giác trên vai, dải ngực, đèn đầu.
- **Kỹ năng:**
  - *Khiên Lượng Tử (Quantum Shield):* mang lớp khiên 2.400. Không bị trúng đòn trong 5 giây thì khiên nạp lại đầy.
  - *Pháo Plasma (Plasma Lance):* mỗi 8 giây, khi có địch trong 520 phía trước, bắn một tia plasma tím trúng mọi lính địch trên đường. Mỗi lính nhận 380 sát thương.

### Ghi chú triển khai kỹ năng

Số liệu chuẩn ở `assets/configs/skills.json`.

- **Lá Chắn Năng Lượng, Khiên Lượng Tử:** kiểu kỹ năng mới `barrier`.
  - `amount` là lượng khiên, `delay` là số giây không bị trúng đòn để nạp lại.
  - Khiên đầy ngay khi lính xuất hiện.
  - Khiên dùng chung lớp khiên đã có, nên vẽ bằng bong bóng khiên quen thuộc.
- **Khóa Mục Tiêu:** thêm trường mới cho kiểu đòn đánh: `expose` (tỷ lệ sát thương nhận thêm) và `exposeSeconds`.
  - Trạng thái mới "bị khóa" làm mọi đòn trúng lính đó mạnh thêm, kể cả cháy.
  - Lính bị khóa có hồng tâm tím trên người.
- **Xung EMP:** trường mới `jamSeconds` cho kiểu đòn đánh.
  - Trạng thái mới "bị nhiễu": mọi kỹ năng chủ động và bị động có máy móc ngừng hoạt động. Gồm đòn đặc biệt, xung, tia, loạt bắn, gọi pháo, màn khói, khiên năng lượng và lá chắn phản xạ.
  - Giáp và sức bền thân thể vẫn còn tác dụng.
  - Lính miễn khống chế thì miễn nhiễu.
  - Lính bị nhiễu có tia điện tím nháy trên đầu.
- **Lá Chắn Phản Xạ:** kiểu bị động mới `deflect`, trường `reflect`. Giống Giáp Gai nhưng áp cho đòn xa thay vì cận chiến.
- **Sửa Chữa Nano:** dùng xung `regen` có sẵn, `target: all`.
- **Pháo Plasma:** dùng kiểu `beam` có sẵn. Tia có `projectile: plasma` thì vẽ màu tím thay cho vàng.

## 3. Nhà, súng/pháo và kỹ năng thời đại

Concept: `art/era07/base_ground.svg`, `base_floor.svg`, `turret_*.svg`. Số liệu chuẩn ở `assets/configs/turrets.json` và `abilities.json`.

| Thành phần | Thiết kế | Thông số khởi điểm |
|---|---|---|
| Nhà – **Pháo Đài Lượng Tử** | Pháo đài gốm trắng ốp tấm lục giác. Có lõi năng lượng tím phát sáng, tháp ăng-ten có vòng tròn lơ lửng, cửa trượt có lục giác màu phe, dải đèn tím chạy quanh. Xây thêm tối đa 2 tầng gốm có khe sáng. | Máu 16.777 · tầng 2: 200 vàng · tầng 3: 500 vàng |
| **Tháp Laser** (Laser Turret) | Đầu phát laser tròn trên trụ xoay. Tia tím liên tục, nóng dần khi giữ một mục tiêu. | 3.000 vàng · 260 sát thương/giây · tầm 560 · nóng thêm 30%/giây, tối đa +120% |
| **Cuộn Tesla** (Tesla Coil) | Cuộn dây đồng quấn quanh trụ, đỉnh là quả cầu năng lượng. Sét đánh mục tiêu rồi nhảy sang 3 lính địch gần đó, mỗi lần nhảy yếu đi. | 4.000 vàng · 320 sát thương · 2,5 giây/phát · tầm 640 · nhảy 3 lần trong 160, mỗi lần còn 70% |
| **Súng Ray** (Railgun) | Hai thanh ray dài kẹp lõi từ, bắn viên đạn siêu tốc xuyên cả hàng địch, bỏ qua phòng thủ. | 5.000 vàng · 900 sát thương · 6 giây/phát · tầm 1.100 · xuyên 5 lính · bỏ qua phòng thủ |
| Kỹ năng thời đại – **Pháo Quỹ Đạo** (Orbital Lance) | Vệ tinh bắn một cột sáng tím từ trời xuống. Cột sáng chạm đất ở lính địch đi đầu (chưa có thì ở giữa chiến trường), rồi quét về phía căn cứ địch. | 2.400 sát thương/giây lên mọi lính địch trong bán kính 90 quanh cột sáng · quét 640 trong 5,5 giây · hồi 110 giây · tốn 7.600 KN mỗi lần |

Ghi chú triển khai:
- **Cuộn Tesla:** kiểu bắn mới `chain` với các trường `chainCount` (số lần nhảy), `chainRange` (khoảng nhảy tối đa) và `chainFalloff` (tỷ lệ sát thương giữ lại sau mỗi lần nhảy). Sét đánh ngay, không có đạn bay. Mỗi lần nhảy chọn lính địch gần nhất chưa bị đánh.
- **Súng Ray:** dùng kiểu `pierce` có sẵn cộng `armorPierce`, với kiểu đạn mới `rail`.
- **Pháo Quỹ Đạo:** kiểu kỹ năng thời đại mới `orbitalBeam`.
  - Trường: `damage` (sát thương mỗi giây), `radius`, `length`, `duration`.
  - Gây sát thương theo từng nhịp 0,25 giây, không bao giờ trúng căn cứ.
  - Thời 07 là thời cuối nên KN không còn để lên thời. Kỹ năng vẫn tốn KN đang tích, khoảng 1,6 lần mức của Thời 06.

## 4. Animation riêng của Thời 07

Các trạng thái chung (Idle, Walk, Attack, Hurt, Death) và quy tắc khung hình giống Thời 01. Trong game dùng animation cutout (`assets/configs/animations.json`). Thêm vào đó là lớp chuyển động thứ cấp: lò xo cho đầu, ăng-ten và khăn.

| Nhân vật | Bộ animation | Ghi chú |
|---|---|---|
| Rô-bốt Kiếm Plasma | `biped_swing` | Chém kiếm plasma |
| Lính Súng Laser | `biped_musket` | Súng giật nhẹ, chớp tím đầu nòng |
| Mô Tô Phản Lực | `hoverbike` (mới) | Thân xe lơ lửng nhấp nhô, lửa phản lực nhấp nháy, chúi mũi khi chạy, đâm thương |
| Drone Sửa Chữa | `drone` (mới) | Lơ lửng nhấp nhô, nghiêng khi bay tới, tay kẹp giật khi bắn, rơi xuống khi gục |
| Cỗ Máy Bộ Chiến | `mech` (mới) | Bước nặng, thân dập xuống mỗi bước, pháo nòng đôi giật mạnh |
| Titan Lượng Tử | `titan` (mới) | Bước rất chậm, lõi ngực đập sáng, pháo tay phải giật, thân ngả ra sau khi bắn |

- Đạn mới:
  - `laser`: tia tím ngắn bay rất nhanh.
  - `plasma`: quả cầu tím lõi trắng.
  - `rail`: vệt trắng tím siêu tốc.
- Sét của Cuộn Tesla vẽ bằng đường gấp khúc tím trắng nối các mục tiêu.
- Pháo Quỹ Đạo vẽ bằng một cột sáng từ trên trời xuống, có vệt cháy dưới đất.

| Lớp | Khung trong game | Concept (2×) | Đơn vị |
|---|---|---|---|
| Nhỏ | 128×128 | 256×256 | Plasma Droid, Laser Trooper, Repair Drone |
| Vừa | 160×128 | 320×256 | Hover Bike |
| Lớn | 160×160 | 320×320 | Mech Walker |
| Siêu lính | 320×256 | 640×512 | Quantum Titan |

## 5. Nền chiến trường

Kiểu nền `future`:
- Trời xanh tím nhạt.
- Rìa siêu đô thị có những tòa tháp mảnh, dải đèn tím chạy dọc tháp.
- Trên cao có làn xe bay với những chấm sáng trôi qua.
- Một thang máy vũ trụ vươn thẳng lên trời, có trạm hình vòng nhấp nháy.
- Hạt năng lượng tím bay lên.

## 6. Màn chơi

- **Trận chính Hạ Giới** (`mortal_match`): cả hai phe bắt đầu ở Thời 01 và tiến hóa tới Thời 07 trong cùng một trận. Đây là cách chơi chính.
- **Màn thử Thời 07 – Thành Phố Trên Mây** (`mortal_stage_era07_trial`, ở chế độ Thử Thời):
  - Cả hai phe bắt đầu ở Thời 07.
  - Chiến trường dài 3.600.
  - Mỗi phe có 5.200 vàng khởi đầu, đủ khoảng 3,5 Rô-bốt Kiếm Plasma.

Ảnh kiểm tra trên máy ảo (`docs/screenshots/`):
- `era07_base_future.png`: pháo đài, quân và nền siêu đô thị.
- `era07_front.png`: giáp lá cà, hồng tâm Khóa Mục Tiêu, khiên năng lượng.
- `realm_map.png`, `main_match_start.png`, `trial_mode.png`: bản đồ khu vực, trận chính, chế độ Thử Thời.
- `era07_orbital_lance.png` (chụp lại sau lượt cân bằng): Pháo Quỹ Đạo mới quét qua hàng lính địch; `balance_units_pass_titan.png`: lính đi lọt qua Titan lên trước.

## 7. Việc tiếp theo

1. Duyệt concept 6 nhân vật, nhà và súng/pháo.
2. ~~Cân bằng chỉ số Thời 01–07 sau khi chơi thử trọn một trận.~~ Xong, xem `docs/ARCHITECTURE.md` mục 11 (Pháo Quỹ Đạo mạnh lên: 2.400 sát thương/giây, bán kính 90, quét 640 trong 5,5 giây).
3. Thiết kế realm tiếp theo (Thiên Giới hoặc Địa Ngục).
