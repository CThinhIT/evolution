# Địa Ngục · Thời 07 – Vực Hư Không (Void Abyss)

Trạng thái: **Concept v1, đã vào game.** Cái bóng của Thời Tương Lai ở Hạ Giới, thời cuối của Địa Ngục. Quy tắc phong cách chung: `realm_overview.md`.

- Concept art (SVG, tỷ lệ 2×): `docs/design/infernal_realm/art/era07/`

## 1. Không khí và bảng màu

Âm Phủ chạm tới hư không: tháp đá đen lơ lửng quanh một hố đen, đường vân năng lượng tím đen, mảnh vỡ trôi ngược lên trời. Quỷ khoác giáp năng lượng đen bóng có vân tím, mắt trắng lạnh.

| Nhóm | Sáng | Tối |
|---|---|---|
| Giáp hư không (đen tím) | `#3A3046` | `#241E2C` |
| Kim loại xám lạnh | `#7E7A88` | `#56525E` |
| Vân năng lượng hư không | `#9A6CF0` | `#5E3CB0` |
| Lõi sáng | `#F2ECFF` | `#C9B8F5` |
| Sừng, xương | `#F2E7CF` | `#CDBB96` |
| Lửa | `#FF8A2B` (lõi `#FFD27A`) | `#E2401E` |
| **Phe người chơi / đối phương** | `#2FB5A8` / `#D9483B` | `#1D7F77` / `#9C2B22` |

## 2. Sáu nhân vật

Chỉ số giống Thời 07 của Hạ Giới.

| ID | Tên | Vai trò | Bộ animation · mẫu Hạ Giới | Giá | HP | Sát thương | Phòng thủ | Tốc chạy | Tốc đánh | Tầm |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| `void_fiend` | Void Fiend · Quỷ Hư Không | Cận chiến | `biped_swing` · plasma_droid | 1480 | 3300 | 365 | 150 | 50 | 1,0 | 46 |
| `void_gunner` | Void Gunner · Quỷ Súng Hư Không | Đánh xa | `biped_musket` · laser_trooper | 1880 | 1700 | 200 | 52 | 46 | 1,2 | 320 |
| `flame_wing_bike` | Flame-Wing Bike · Mô Tô Cánh Lửa | Đột kích | `hoverbike` · hover_bike | 2600 | 3850 | 250 | 140 | 125 | 1,1 | 50 |
| `eye_drone` | Eye Drone · Drone Mắt Quỷ | Hỗ trợ | `drone` · repair_drone | 2150 | 1900 | 90 | 70 | 48 | 0,8 | 240 |
| `horned_mech` | Horned Mech · Mech Sừng | Đỡ đòn | `mech` · mech_walker | 4200 | 11000 | 470 | 300 | 30 | 0,45 | 160 |
| `void_titan` | Void Titan · Ma Thần Hư Không | **Siêu lính** | `titan` · quantum_titan | 18800 | 30000 | 420 | 240 | 20 | 0,5 | 340 |

- **Quỷ Hư Không:** quỷ giáp đen bóng vân tím, sừng phát sáng, lưỡi kiếm năng lượng tím. Màu phe: dải trên vai, đai, vạch trên sừng. *Màn Hư Không (Void Veil):* khiên 400 máu, không bị trúng 3 giây thì nạp đầy.
- **Quỷ Súng Hư Không:** quỷ cao giáp nhẹ, súng dài có lõi tím, mắt kính một tròng. Màu phe: khăn, đai, ống tay. *Khóa Hồn (Soul Lock):* mỗi phát thứ 3 khóa mục tiêu, nó nhận thêm 20% sát thương trong 4 giây.
- **Mô Tô Cánh Lửa:** mô tô bay thân đen, hai cánh lửa tím hai bên, quỷ lái cúi rạp. Màu phe: dải trên thân, khăn bay. *Xung Hư Không (Void Pulse):* đòn đầu ×1,8 và làm kỹ năng mục tiêu ngừng 3 giây; nạp lại sau 3 giây.
- **Drone Mắt Quỷ:** quả cầu kim loại có một con mắt quỷ lớn, bốn cánh dơi kim loại, tia sửa chữa tím. Màu phe: vòng quanh mắt, dải trên cánh. *Ánh Mắt Hồi Sinh (Mending Gaze):* mỗi 6 giây đồng minh trong 200 hồi 30 máu/giây trong 3 giây.
- **Mech Sừng:** robot hai chân khổng lồ, buồng lái là đầu quỷ sừng cong, pháo plasma trên vai. Màu phe: dải trên giáp vai, cờ. *Giáp Phản Hồn (Soul Deflector):* đạn trúng nó dội lại 30% cho kẻ bắn.
- **Ma Thần Hư Không:** quỷ thần khổng lồ giáp đen, vầng hố đen sau lưng, hai sừng như lưỡi liềm, lõi tím giữa ngực. Màu phe: dải đai, khăn choàng. *Khiên Hư Không (Void Shield):* khiên 2.400, không bị trúng 5 giây thì nạp đầy. *Tia Hủy Diệt (Annihilation Ray):* mỗi 8 giây bắn tia dài 520, 380 sát thương cho mọi địch trên đường.

## 3. Nhà, súng/pháo và kỹ năng thời đại

| Thành phần | Thiết kế | Thông số |
|---|---|---|
| Nhà – **Tháp Hư Không** | Tháp đá đen nhọn có vân tím, lõi tím lơ lửng trên đỉnh, mảnh đá trôi quanh, cổng hình con mắt, cờ màu phe. Tầng thêm: sàn kim loại đen có vân tím. | Máu 16.777 |
| **Tia Hư Không** (Void Ray) · mẫu turret_laser_turret | Tháp có thấu kính tím bắn tia nóng dần. | 3.000 vàng · 260/giây, nóng dần +30%/giây, tối đa +120% · tầm 560 |
| **Cuộn Hư Không** (Void Coil) · mẫu turret_tesla_coil | Cột sừng xoắn phóng sét tím nhảy 3 lần. | 4.000 vàng · 320 · 2,5 giây · tầm 640 |
| **Súng Ray Hư Không** (Void Rail) · mẫu turret_railgun | Súng ray dài nòng đôi, xuyên 5, bỏ qua giáp. | 5.000 vàng · 900 · 6 giây · tầm 1.100 |
| Kỹ năng – **Hố Đen Vực Thẳm** (Abyssal Singularity) | Một hố đen mở ra trên lính địch đi đầu rồi trôi về phía nhà địch dài 640 trong 5,5 giây, nghiền mọi lính địch trong bán kính 90 (2.400 sát thương/giây). | Hồi 110 giây · tốn 7.600 KN |

Nền chiến trường `voidAbyss`: dáng siêu đô thị của Thời 07 Hạ Giới, tô lại thành tháp đá đen vân tím dưới trời hư không.
