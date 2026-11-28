# Hạ Giới · Thời 02 – Cổ Đại (Bronze Age)

Trạng thái: **Concept v1**. Đã chốt hình khối, màu, tỷ lệ và chỉ số khởi điểm cho 6 nhân vật. Căn cứ, tháp và kỹ năng thời đại mới có thiết kế chữ. Chưa phải sprite cuối.

Vị trí trong game: thời thứ hai trong 7 thời của Realm 01 – Hạ Giới (xem `docs/design/game_design.md`). Quy tắc phong cách chung (nét, đổ bóng, lớp màu phe, hướng nhìn, khung hình) giống Thời 01, xem `era01_primitive.md`.

- Concept art (SVG, tỷ lệ 2×): `docs/design/mortal_realm/art/era02/`
- Concept sheet chung cho các thời: `docs/design/mortal_realm/concept_sheet.html#era02`

## 1. Chủ đề

Đồng thau, vải lanh và mặt trời. Quân đội bắt đầu có kỷ luật và đội hình; lần đầu xuất hiện chiến xa, thầy tế và thành đất nung. Bản sắc riêng của thời này là **tín ngưỡng mặt trời**: biểu tượng đĩa mặt trời xuất hiện trên khiên, mũ thầy tế, gậy, vầng sau đầu Khổng Tượng Đồng và cờ căn cứ.

### Bảng màu Thời 02

| Nhóm | Sáng | Tối |
|---|---|---|
| Da người | `#E7A374` | `#C47F55` |
| Đồng thau | `#D19A4A` (sáng `#F2CB82`) | `#9A6526` |
| Vải lanh | `#EFE4CC` | `#CDBF9F` |
| Da thuộc | `#8E5B34` | `#6A4124` |
| Ngựa | `#9A6440` | `#714528` |
| Gỗ | `#A06C3E` | `#74492A` |
| Vàng mặt trời | `#F7C548` | `#FFE38A` |
| Lò lửa | `#FFB23E` | `#FF6A2B` |
| **Phe người chơi / đối phương** | `#2FB5A8` / `#D9483B` | `#1D7F77` / `#9C2B22` |

## 2. Sáu nhân vật

Chỉ số là **giá trị khởi điểm**, mạnh hơn Thời 01 khoảng 1,6–1,8 lần để việc tiến hóa có ý nghĩa.

| ID | Tên | Vai trò | Lớp | Giá | HP | Sát thương | Phòng thủ | Tốc chạy | Tốc đánh | Tầm |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| `bronze_spearman` | Bronze Spearman · Lính Giáo Đồng | Cận chiến tiền tuyến | Nhỏ | 120 | 260 | 30 | 14 | 46 | 1,0 | 40 |
| `bronze_archer` | Bronze Archer · Cung Thủ Đồng | Đánh xa | Nhỏ | 160 | 150 | 24 | 5 | 50 | 0,9 | 190 |
| `war_chariot` | War Chariot · Chiến Xa | Đột kích tốc độ | Vừa | 220 | 300 | 38 | 12 | 105 | 1,0 | 30 |
| `sun_priest` | Sun Priest · Thầy Tế Mặt Trời | Hỗ trợ, phép tầm trung | Nhỏ | 240 | 170 | 16 | 6 | 42 | 0,7 | 150 |
| `bastion_guard` | Bastion Guard · Vệ Binh Thành Lũy | Đỡ đòn hạng nặng | Lớn | 380 | 900 | 34 | 36 | 30 | 0,6 | 40 |
| `bronze_colossus` | Bronze Colossus · Khổng Tượng Đồng | **Siêu lính** | Siêu lính | 1600 | 2600 | 95 | 34 | 18 | 0,35 | 70 |

### Bronze Spearman – Lính Giáo Đồng
- **Tính cách:** Kỷ luật, đi thành hàng, bước theo nhịp trống. Đông thì mạnh, đứng lẻ thì yếu.
- **Silhouette:** Mũ đồng có mào màu phe, khiên tròn biểu tượng mặt trời, giáo dài chĩa ngang qua khiên.
- **Vùng màu phe:** Mào mũ, mặt khiên, váy giáp.
- **Kỹ năng – Đội Hình Khiên (Shield Wall):** Mỗi Lính Giáo Đồng khác đứng trong 60 px cho +6 phòng thủ, tối đa +12.

### Bronze Archer – Cung Thủ Đồng
- **Tính cách:** Bình tĩnh, nhắm lâu, bắn chắc. Luôn đứng sau hàng giáo.
- **Silhouette:** Khăn lanh quấn đầu có đuôi, cung cong kéo căng, ống tên sau lưng.
- **Vùng màu phe:** Dải khăn, viền váy, quấn tay cầm cung, lông đuôi tên.
- **Kỹ năng – Tên Lửa (Fire Arrow):** Mỗi phát thứ 4 là tên lửa, đốt 6 sát thương mỗi giây trong 3 giây.

### War Chariot – Chiến Xa
- **Tính cách:** Người đánh xe liều lĩnh, thích lao xuyên đội hình địch hơn là đứng lại đánh.
- **Silhouette:** Bánh xe lớn có lưỡi hái ở trục, ngựa khoác vải màu phe, người lái giơ kiếm cong.
- **Vùng màu phe:** Vải khoác ngựa, chùm lông trên đầu ngựa, mào mũ và dải chéo của người lái, viền thùng xe.
- **Kỹ năng – Xung Phong (Charge):** Lần va chạm đầu tiên gây gấp đôi sát thương và hất lùi lính cỡ nhỏ.

### Sun Priest – Thầy Tế Mặt Trời
- **Tính cách:** Điềm đạm, nói ít, tin rằng mặt trời luôn chọn phe chiến thắng.
- **Silhouette:** Áo lanh dài, cổ áo vàng rộng, mũ cao có đĩa mặt trời, gậy vàng đầu hình mặt trời.
- **Vùng màu phe:** Dải chéo, viền áo, tâm đĩa mặt trời trên mũ và gậy.
- **Kỹ năng – Khiên Ánh Dương (Sunward Ward):** Mỗi 6 giây tạo một lớp khiên chặn 60 sát thương cho đồng minh máu thấp nhất trong 160 px.
- Khác với Pháp Sư Bộ Lạc (hồi máu theo vùng), Thầy Tế chặn sát thương trước cho một mục tiêu, hợp để giữ lính đỡ đòn.

### Bastion Guard – Vệ Binh Thành Lũy
- **Tính cách:** Im lặng sau mặt nạ đồng. Chưa ai từng thấy mặt anh ta.
- **Silhouette:** Khiên tháp cao gần bằng người, mũ che kín mặt có mào lớn, giáp vảy đồng.
- **Vùng màu phe:** Mào mũ, áo choàng, váy giáp, hai dải ngang trên khiên.
- **Kỹ năng – Tường Đồng (Bronze Wall):** Chặn hoàn toàn 1 đòn đánh xa mỗi 3 giây.

### Bronze Colossus – Khổng Tượng Đồng (siêu lính)
- **Quy tắc siêu lính:** 1.600 Battle Gold, hồi triệu hồi 50 giây, mỗi phe tối đa 1 trên sân.
- **Tính cách:** Bức tượng thần mặt trời được các thầy tế thổi hồn bằng lò lửa trong ngực. Chậm, nặng và gần như không thể cản.
- **Silhouette:** Vầng mặt trời sau đầu, lò lửa sáng giữa ngực, giáo khổng lồ buộc cờ màu phe.
- **Vùng màu phe:** Khố, cờ trên giáo.
- **Kỹ năng:**
  - *Tia Mặt Trời (Solar Beam):* mỗi 10 giây bắn một tia thẳng dài 320 px, gây 120 sát thương cho mọi địch trên đường.
  - *Thân Đồng (Bronze Body):* miễn choáng và hất lùi, nhận ít hơn 30% sát thương từ đòn đánh xa.

### Ghi chú triển khai kỹ năng (giai đoạn 3)

Đã chạy trong game, số liệu ở `assets/configs/skills.json`. Những chỗ thiết kế chữ chưa nói rõ được chốt như sau:

- **Đội Hình Khiên:** 60 tính theo khoảng hở giữa hai thân lính, nên chỉ lính đứng sát trước/sau được tính; lính giữa hàng được +12, hai đầu +6.
- **Tên Lửa:** sát thương cháy bỏ qua phòng thủ, gây theo từng cụm 0,5 giây; cháy mới làm mới thời gian, không cộng dồn.
- **Xung Phong:** "lần va chạm đầu tiên" là đòn đầu tiên trong đời chiến xa vào một lính; hất lùi 60.
- **Khiên Ánh Dương:** chọn đồng minh có tỷ lệ máu thấp nhất (kể cả thầy tế); khiên không cộng dồn, giữ lớp lớn hơn.
- **Tường Đồng:** "đòn đánh xa" là mọi đòn có đạn: lính đánh xa, súng/pháo, thiên thạch, tia.
- **Tia Mặt Trời:** sẵn sàng ngay khi Khổng Tượng xuất hiện, bắn khi có lính địch trong 320 phía trước; không trúng căn cứ.
- **Thân Đồng:** miễn cả hất lùi của kỹ năng thời đại Đoàn Chiến Xa.

## 3. Nhà, súng/pháo và kỹ năng thời đại

Concept: `art/era02/base_ground.svg`, `base_floor.svg`, `turret_*.svg`. Số liệu chuẩn ở `assets/configs/turrets.json`.

| Thành phần | Thiết kế | Thông số khởi điểm |
|---|---|---|
| Nhà – **Thành Đất Nung** | Tường gạch đất nung, cổng bọc đồng có biểu tượng mặt trời, tháp bậc, cờ màu phe. Xây thêm tối đa 2 tầng gạch có ban công đá viền đồng. | Máu 1.600 · tầng 2: 200 vàng · tầng 3: 500 vàng |
| **Nỏ Đồng** (Bronze Scorpion) | Nỏ lớn bọc đồng trên giá. Mũi tên xuyên 2 mục tiêu. | 260 vàng · 55 sát thương · 2 giây/phát · tầm 560 |
| **Gương Thiêu** (Burning Mirror) | Gương đồng lõm trên chân ba hội tụ nắng thành tia. Càng giữ lâu trên một mục tiêu càng nóng. | 380 vàng · 30 sát thương/giây · +15%/giây, tối đa +60% · tầm 440 |
| **Máy Bắn Đá** (Onager) | Khung gỗ với cần ném hũ lửa. Chậm, nổ lan rộng. | 520 vàng · 90 sát thương · 4 giây/phát · tầm 620 · nổ lan 90 |
| Kỹ năng thời đại – **Đoàn Chiến Xa** | 4 chiến xa ánh vàng lao ngang sân. | 120 sát thương và hất lùi · hồi 80 giây · tốn 500 KN mỗi lần |

## 4. Animation riêng của Thời 02

Các trạng thái chung (Idle, Walk, Attack, Hurt, Death) và quy tắc khung hình giống Thời 01.

| Trạng thái | Frame | FPS | Lặp | Ghi chú |
|---|---:|---:|---|---|
| Walk (War Chariot) | 6 | 12 | Có | Nhịp phi, bánh xe xoay theo tốc độ chạy. |
| Solar Beam (siêu lính) | 10 | 12 | Không | Tia gây sát thương từ frame 5 đến frame 8. |
| Walk (siêu lính) | 8 | 8 | Có | Mỗi bước rung nhẹ màn hình, lò lửa trong ngực sáng theo nhịp. |

| Lớp | Khung trong game | Concept (2×) | Đơn vị |
|---|---|---|---|
| Nhỏ | 128×128 | 256×256 | Bronze Spearman, Bronze Archer, Sun Priest |
| Vừa | 160×128 | 320×256 | War Chariot |
| Lớn | 160×160 | 320×320 | Bastion Guard |
| Siêu lính | 320×256 | 640×512 | Bronze Colossus |

## 5. Việc tiếp theo

1. Duyệt concept 6 nhân vật.
2. ~~Thiết kế Thời 03 – Trung Cổ.~~ Xong, xem `era03_medieval.md`.
3. Vẽ concept căn cứ, tháp và hiệu ứng kỹ năng thời đại cho Thời 01 và 02.
