# Địa Ngục · Thời 01 – Hồng Hoang Ngục (Primordial Pit)

Trạng thái: **Concept v1, đã vào game.** Vị trí: thời đầu của Địa Ngục, cái bóng của Thời Nguyên Thủy ở Hạ Giới (xem `realm_overview.md`).

- Concept art (SVG, tỷ lệ 2×): `docs/design/infernal_realm/art/era01/`
- Concept sheet: `docs/design/infernal_realm/concept_sheet.html`

## 1. Không khí và bảng màu

Âm Phủ thuở hồng hoang: hầm lưu huỳnh dưới lòng đất, chưa có điện đài hay xiềng xích, chỉ có đá đen, dung nham và những con quỷ đầu tiên. Quỷ dùng chùy đá và cục than hồng như người tiền sử dùng rìu đá. Lửa là thứ duy nhất phát sáng.

| Nhóm | Sáng | Tối |
|---|---|---|
| Da tiểu quỷ (tro tím) | `#8C6A86` | `#674A63` |
| Đá bazan, hắc diện thạch | `#4B4248` | `#2F282D` |
| Lông chó ngục | `#4A3F46` | `#33292F` |
| Xương, sừng, nanh | `#F2E7CF` | `#CDBB96` |
| Lửa, dung nham | `#FF8A2B` (lõi `#FFD27A`) | `#E2401E` |
| Hồn ma trơi | `#E9E2FF` | `#B9A8E8` |
| Đồng thau đèn lồng | `#C9912C` | `#8E6420` |
| **Phe người chơi** | `#2FB5A8` | `#1D7F77` |
| **Phe đối phương** | `#D9483B` | `#9C2B22` |

## 2. Sáu nhân vật

Chỉ số theo cùng đường cong với Hạ Giới Thời 01 để hai realm có nhịp như nhau. Khác biệt nằm ở kỹ năng: nhiều đòn đốt.

| ID | Tên | Vai trò | Lớp | Giá | HP | Sát thương | Phòng thủ | Tốc chạy | Tốc đánh | Tầm |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| `pit_imp` | Pit Imp · Tiểu Quỷ Hầm Lửa | Cận chiến tiền tuyến | Nhỏ | 50 | 140 | 17 | 7 | 54 | 1,1 | 28 |
| `ember_flinger` | Ember Flinger · Quỷ Ném Lửa | Đánh xa | Nhỏ | 70 | 80 | 13 | 3 | 50 | 0,8 | 175 |
| `hellhound` | Hellhound · Chó Ngục | Đột kích tốc độ | Vừa | 90 | 125 | 24 | 5 | 96 | 1,4 | 26 |
| `soul_wisp` | Soul Wisp · Ma Trơi | Hỗ trợ, phép tầm trung | Nhỏ | 110 | 90 | 10 | 4 | 44 | 0,7 | 150 |
| `magma_golem` | Magma Golem · Quỷ Đá Dung Nham | Đỡ đòn hạng nặng | Lớn | 180 | 540 | 21 | 22 | 30 | 0,6 | 34 |
| `lava_behemoth` | Lava Behemoth · Cự Thú Dung Nham | **Siêu lính** | Siêu lính | 800 | 1450 | 58 | 20 | 22 | 0,4 | 60 |

### Pit Imp – Tiểu Quỷ Hầm Lửa
- **Tính cách:** Lít nhít, hỗn, chạy nhanh hơn chiến binh người một chút. Đông và rẻ.
- **Silhouette:** Thân lùn bụng tròn, hai sừng cong, tai nhọn, đuôi có mũi tên, chùy đá nóng đỏ ở đầu.
- **Vùng màu phe:** Khố, dây buộc cổ tay, vạch sơn trên sừng.
- **Kỹ năng – Chùy Nung (Searing Club):** Mỗi đòn thứ 3 làm mục tiêu bỏng 4 sát thương/giây trong 3 giây.

### Ember Flinger – Quỷ Ném Lửa
- **Tính cách:** Gầy, lưng gù, cười khục khặc mỗi lần ném.
- **Silhouette:** Tay dài, túi da đựng than hồng đeo hông, một cục lửa cháy trong bàn tay giơ cao.
- **Vùng màu phe:** Túi than, băng trán.
- **Kỹ năng – Cầu Lửa Nổ (Bursting Fireball):** Mỗi lần ném thứ 3 nổ lan 55 quanh mục tiêu.

### Hellhound – Chó Ngục
- **Tính cách:** Đói, lao thẳng vào hàng sau.
- **Silhouette:** Chó bốn chân lông tro, bờm lửa trên gáy, mắt cam, khe dung nham dọc sườn, đuôi lửa.
- **Vùng màu phe:** Vòng cổ có gai, tấm vải trên lưng.
- **Kỹ năng – Nanh Lửa (Fire Fang):** Đòn đầu tiên lao vào +70% sát thương và làm bỏng 5 sát thương/giây trong 3 giây. Hạ gục mục tiêu thì +20% tốc chạy trong 3 giây.

### Soul Wisp – Ma Trơi
- **Tính cách:** Linh hồn lửa lạnh trôi lơ lửng, cầm đèn lồng xương.
- **Silhouette:** Ngọn lửa ma hình giọt nước, mắt rỗng, đuôi khói. Dưới thân là vòng lửa ma, một tay cầm đèn lồng.
- **Vùng màu phe:** Dải vải buộc đèn lồng, nắp đèn.
- **Kỹ năng – Ánh Ma Trơi (Ghost Light):** Khi xuất hiện và mỗi 5 giây, mọi đồng minh bị thương trong bán kính 130 hồi 4 HP mỗi giây trong 3 giây.
- Bắn ngọn lửa ma (đạn `soulfire`).

### Magma Golem – Quỷ Đá Dung Nham
- **Tính cách:** Chậm, nặng, không biết đau.
- **Silhouette:** Khối đá bazan vai rộng, khe dung nham sáng trên ngực, cánh tay sau là khối đá lớn che thân như khiên, đầu nhỏ có hai sừng ngắn.
- **Vùng màu phe:** Đai thắt lưng, dây đeo chéo vai.
- **Kỹ năng – Da Dung Nham (Magma Hide):** Phản 30% sát thương cận chiến nhận vào lên kẻ đánh, bỏ qua phòng thủ.

### Lava Behemoth – Cự Thú Dung Nham (siêu lính)
- **Quy tắc siêu lính:** 800 vàng, hồi triệu hồi 45 giây, mỗi phe tối đa 1 con.
- **Tính cách:** Quái thú bốn chân to như đồi, lưng mọc núi lửa nhỏ, một tiểu quỷ ngồi trên lưng cầm cờ.
- **Silhouette:** Lưng gù có ba ụ núi lửa phun khói, sừng cong lớn, hàm dưới có nanh, chân cột đá, khe dung nham khắp thân.
- **Vùng màu phe:** Cờ của quỷ cưỡi, tấm phủ lưng.
- **Kỹ năng:**
  - *Dậm Núi Lửa (Volcanic Stomp):* mỗi đòn thứ 3 nổ lan 120 phía trước và làm bỏng 6 sát thương/giây trong 3 giây.
  - *Hơi Thở Lưu Huỳnh (Brimstone Breath):* mỗi 8 giây, khi có địch trong 180 phía trước, phun lửa: mọi lính địch trong vùng đó nhận 40 sát thương và bỏng 8 sát thương/giây trong 3 giây.

## 3. Nhà, súng/pháo và kỹ năng thời đại

| Thành phần | Thiết kế | Thông số |
|---|---|---|
| Nhà – **Hang Quỷ Hồng Hoang** | Gò đá đen có miệng hang đỏ rực làm cổng, hai nanh đá cong hai bên, hàng rào xương, cột sọ cắm cờ màu phe, vũng dung nham. Tầng xây thêm là gờ đá có gai và chậu lửa. | Máu 1.000 · tầng 2: 200 vàng · tầng 3: 500 vàng |
| **Đầu Lâu Phun Lửa** (Skull Spitter) | Đầu lâu có sừng đặt trên cột đá, phun cầu lửa. Bắn nhanh, một mục tiêu. | 100 vàng · 12 sát thương · 0,8 giây/phát · tầm 420 |
| **Vạc Lưu Huỳnh** (Brimstone Cauldron) | Vạc đá trên giá xương, lửa cháy bên dưới, nghiêng hắt cục lưu huỳnh sôi. Nổ lan nhỏ. | 180 vàng · 34 sát thương · 2,2 giây/phát · tầm 480 · nổ lan 50 |
| **Miệng Phun Dung Nham** (Lava Spout) | Núi lửa nhỏ, miệng phun bắn bom dung nham bay vòng cao. Chậm, nổ lan rộng. | 300 vàng · 60 sát thương · 3,5 giây/phát · tầm 560 · nổ lan 80 |
| Kỹ năng thời đại – **Mạch Dung Nham Phun Trào** (Magma Eruption) | Mặt đất nứt và phun cột dung nham thành dải từ lính địch đầu hàng lùi về phía nhà địch. Mỗi cột nổ quanh chân và làm bỏng. | 8 cột trong 2,5 giây, dải dài 520 · mỗi cột 65 sát thương, nổ lan 65, hất lùi 20, bỏng 6/giây trong 3 giây · hồi 75 giây · tốn 200 KN mỗi lần. Vào một hàng 6 lính cùng thời: hạ 5, lấy 70% máu, hoàn lại 330% KN (Mưa Đá Núi Lửa của Hạ Giới: 4 · 67% · 280%) |

## 4. Khung hình

| Lớp | Khung trong game | Concept (2×) | Đơn vị | Bộ animation |
|---|---|---|---|---|
| Nhỏ | 128×128 | 256×256 | Pit Imp, Ember Flinger | `biped_swing`, `biped_throw` |
| Nhỏ (bay) | 128×128 | 256×256 | Soul Wisp | `drone` |
| Vừa | 160×128 | 320×256 | Hellhound | `quadruped` |
| Lớn | 160×160 | 320×320 | Magma Golem | `biped_shield` |
| Siêu lính | 320×256 | 640×512 | Lava Behemoth | `mammoth` |

Dùng lại các bộ animation có sẵn của Hạ Giới, nên rig đặt tên bộ phận giống quân Hạ Giới cùng bộ.
