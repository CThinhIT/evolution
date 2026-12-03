# Hạ Giới · Thời 01 – Nguyên Thủy (Primitive Land)

Trạng thái: **Concept v1.1**. Đã chốt hình khối, màu, tỷ lệ và chỉ số khởi điểm cho 6 nhân vật. Căn cứ, tháp và kỹ năng thời đại mới có thiết kế chữ, chưa có concept art. Chưa phải sprite cuối.

Vị trí trong game: thời đầu tiên trong 7 thời của Realm 01 – Hạ Giới (xem `docs/design/game_design.md`).

- Concept art (SVG, tỷ lệ 2×): `docs/design/mortal_realm/art/era01/`
- Concept sheet chung cho các thời: `docs/design/mortal_realm/concept_sheet.html#era01`
  (mở qua static server, ví dụ `python -m http.server --directory docs/design`, rồi vào `/mortal_realm/concept_sheet.html`, để ảnh tải được và tính năng đổi màu phe hoạt động)

## 1. Quy tắc phong cách

Các quy tắc này áp dụng cho cả Hạ Giới; mỗi thời đổi chất liệu và bảng màu riêng nhưng giữ nét, tỷ lệ và lớp màu phe.

| Hạng mục | Quy tắc |
|---|---|
| Hình khối | Thân tròn, tay chân mập, đầu ≈ 1/2,6 chiều cao. Góc nhọn chỉ cho vũ khí, nanh, lông vũ (điểm báo nguy hiểm). |
| Nét viền | Nâu đen `#2A1B12`, 4 px ở concept 2× (2 px trong game), bo tròn đầu nét và góc. |
| Đổ bóng | Một tầng màu tối hơn, không gradient trên thân. Chỉ phép thuật và dung nham được phát sáng. |
| Màu phe | Khăn, đai, lông vũ, áo choàng, cờ nằm trên **lớp mask riêng**, tô lại khi chạy game. |
| Hướng nhìn | Mọi nhân vật vẽ quay mặt sang **phải**. Phe đối phương lật ngang khi chạy game. |
| Đọc ở 64 px | Mỗi binh chủng có một hình dạng nhận ra ngay khi thu nhỏ (xem mục "Silhouette"). |

### Bảng màu Thời 01

| Nhóm | Sáng | Tối |
|---|---|---|
| Da người | `#E7A374` | `#C47F55` |
| Tóc | `#3A2418` | — |
| Đá | `#A3A8AD` | `#71777E` |
| Gỗ | `#A06C3E` | `#74492A` |
| Da thú | `#C8955C` | `#96683A` |
| Xương, ngà | `#F2E7CF` | `#CDBB96` |
| Lông thú hoang | `#D08A45` | `#A2652C` |
| Lông ma mút | `#7E4A32` | `#5E3423` |
| Hổ phách / dung nham | `#FFB23E` (sáng `#FFE38A`) | `#FF6A2B` |
| **Phe người chơi** | `#2FB5A8` | `#1D7F77` |
| **Phe đối phương** | `#D9483B` | `#9C2B22` |

Trong file SVG, vùng màu phe dùng class `pe-team`, `pe-team-d` (fill) và `pe-team-s`, `pe-team-ds` (stroke), đọc từ CSS variable `--team` / `--team-dark`.

## 2. Sáu nhân vật

Chỉ số là **giá trị khởi điểm** để cân bằng. Khoảng cách tính bằng pixel thế giới (chiến trường cao 720 px). Tốc đánh tính bằng số đòn mỗi giây.

| ID | Tên | Vai trò | Lớp kích thước | Giá (Battle Gold) | HP | Sát thương | Phòng thủ | Tốc chạy | Tốc đánh | Tầm |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| `stone_warrior` | Stone Warrior · Chiến Binh Đá | Cận chiến tiền tuyến | Nhỏ | 50 | 150 | 18 | 8 | 48 | 1,0 | 28 |
| `tribal_hunter` | Tribal Hunter · Thợ Săn Bộ Lạc | Đánh xa | Nhỏ | 70 | 85 | 14 | 3 | 52 | 0,8 | 170 |
| `wild_beast` | Wild Beast · Thú Hoang Nanh Kiếm | Đột kích tốc độ | Vừa | 90 | 120 | 26 | 5 | 92 | 1,4 | 26 |
| `tribal_shaman` | Tribal Shaman · Pháp Sư Bộ Lạc | Hỗ trợ, phép tầm trung | Nhỏ | 110 | 95 | 10 | 4 | 42 | 0,7 | 140 |
| `mammoth_guardian` | Mammoth Guardian · Hộ Vệ Ma Mút | Đỡ đòn hạng nặng | Lớn | 180 | 520 | 22 | 22 | 32 | 0,6 | 34 |
| `mammoth_king` | Mammoth King · Vua Ma Mút | **Siêu lính** | Siêu lính | 800 | 1400 | 60 | 20 | 22 | 0,4 | 60 |

### Stone Warrior – Chiến Binh Đá
- **Tính cách:** Gan lì, ồn ào, luôn xông lên đầu tiên. Rẻ và bền, là xương sống của mọi đợt tấn công.
- **Silhouette:** Thân lùn vuông, chùy đá to hơn cả đầu giơ phía trước, giáp vai bằng xương.
- **Vùng màu phe:** Dây đeo chéo ngực, đai lưng, vạch sơn trên má.
- **Kỹ năng – Đập Đá (Rock Smash):** Mỗi đòn thứ 4 làm choáng mục tiêu 0,6 giây.

### Tribal Hunter – Thợ Săn Bộ Lạc
- **Tính cách:** Lặng lẽ, mắt tinh, luôn giữ khoảng cách. Rất dễ gục nếu bị áp sát.
- **Silhouette:** Dáng cao gầy, lông vũ trên băng đô, ngọn lao chĩa chéo về phía trước, bó lao sau lưng.
- **Vùng màu phe:** Băng đô, một lông vũ, khố, lông đuôi lao, vạch sơn mặt.
- **Kỹ năng – Lao Xuyên (Piercing Javelin):** Mỗi lần ném thứ 3 xuyên qua tối đa 2 mục tiêu.

### Wild Beast – Thú Hoang Nanh Kiếm (biệt danh trong bộ lạc: Fangback)
- **Tính cách:** Hung hãn, khó kiểm soát, lao thẳng vào hàng sau của địch.
- **Silhouette:** Thân ngang bốn chân, cặp nanh kiếm trắng dài, yên vải màu phe trên lưng.
- **Vùng màu phe:** Yên vải, vạch sơn trên má.
- **Kỹ năng – Vồ Mồi (Pounce):** Đòn đầu tiên lao vồ, +80% sát thương. Hạ gục mục tiêu thì +20% tốc chạy trong 3 giây.

### Tribal Shaman – Pháp Sư Bộ Lạc
- **Tính cách:** Già và bí ẩn, nói chuyện với linh hồn tổ tiên qua viên hổ phách trên gậy.
- **Silhouette:** Áo choàng hình chuông, mặt nạ gỗ mắt phát sáng, quạt lông vũ, gậy có tinh thể hổ phách.
- **Vùng màu phe:** Áo choàng lá, tay áo, lông vũ xen kẽ trên vương miện.
- **Kỹ năng – Phúc Lành Tổ Tiên (Ancestral Blessing):** Mỗi 4 giây hồi 12 HP cho đồng minh trong bán kính 120 px.

### Mammoth Guardian – Hộ Vệ Ma Mút
- **Tính cách:** Điềm tĩnh, chậm chạp, không bao giờ lùi bước.
- **Silhouette:** Mũ sọ ma mút có ngà, khiên tròn lớn che thân, chùy xương giơ sau lưng.
- **Vùng màu phe:** Đai lưng, vạch trên mũ, huy hiệu xoắn ốc giữa khiên, vạch sơn mặt.
- **Kỹ năng – Tường Ngà (Tusk Wall):** Khi HP dưới 50%, giơ khiên giảm 40% sát thương nhận vào trong 4 giây. Hồi chiêu 12 giây.

### Mammoth King – Vua Ma Mút (siêu lính)
- **Quy tắc siêu lính:** 800 Battle Gold, hồi triệu hồi 45 giây, mỗi phe tối đa 1 con trên sân.
- **Tính cách:** Vị vua cổ xưa của thung lũng núi lửa, cõng cả bộ lạc trên lưng.
- **Silhouette:** Khối lưng gù khổng lồ, ngà cong quấn vòng hổ phách, vương miện xương, cột totem và cờ trên lưng.
- **Vùng màu phe:** Hai lá cờ, đôi cánh trên đỉnh totem, dải sơn trên totem.
- **Kỹ năng:**
  - *Dậm Đất (Earthshaker Stomp):* mỗi đòn thứ 3 là một cú dậm, sát thương diện rộng 120 px phía trước, hất lùi lính địch cỡ nhỏ.
  - *Tiếng Gầm Cổ Đại (Ancient Roar):* khi xuất hiện và sau mỗi 20 giây, quân mình trong bán kính 200 px được +20% sát thương trong 6 giây. Vết nứt dung nham trên đầu sáng rực khi gầm.

### Ghi chú triển khai kỹ năng (giai đoạn 3)

Đã chạy trong game, số liệu ở `assets/configs/skills.json`. Những chỗ thiết kế chữ chưa nói rõ được chốt như sau:

- **Lao Xuyên:** phát thứ 3 trúng mục tiêu và thêm tối đa 2 lính ngay phía sau (mỗi lính cách lính trước không quá 140).
- **Vồ Mồi:** "đòn đầu tiên" là đòn đầu tiên trong đời con thú vào một lính. Tăng tốc 20% trong 3 giây sau *mỗi* lần hạ một lính.
- **Phúc Lành Tổ Tiên:** hồi cả chính pháp sư; vòng sáng xanh chỉ hiện khi có người được hồi.
- **Dậm Đất:** đánh lan bán kính 120 quanh mục tiêu, hất lùi lính cỡ nhỏ 45.
- **Tiếng Gầm Cổ Đại:** tác dụng cả lên Vua Ma Mút.
- Đòn đánh vào căn cứ là đòn thường: không tính vào "đòn thứ N", không dùng mất đòn mở màn.

## 3. Nhà, súng/pháo và kỹ năng thời đại

Concept: `art/era01/base_ground.svg`, `base_floor.svg`, `turret_*.svg`. Số liệu chuẩn ở `assets/configs/turrets.json`.

| Thành phần | Thiết kế | Thông số khởi điểm |
|---|---|---|
| Nhà – **Trại Lửa Đá** | Hàng rào cọc nhọn, lều da thú, đống lửa, totem màu phe. Xây thêm tối đa 2 tầng giàn gỗ có mái da; mỗi tầng một ban công lắp súng/pháo. | Máu 1.000 · tầng 2: 200 vàng · tầng 3: 500 vàng |
| **Ná Đá** (Rock Sling) | Khung gỗ chạc trên chân ba, dải da căng giữ hòn đá. Bắn nhanh, một mục tiêu. | 100 vàng · 12 sát thương · 0,8 giây/phát · tầm 420 |
| **Ụ Lao Lửa** (Fire Spear Nest) | Ụ đá với giá phóng nghiêng, lao tẩm lửa. Nổ lan nhỏ. | 180 vàng · 34 sát thương · 2,2 giây/phát · tầm 480 · nổ lan 50 |
| **Cần Bật Đá** (Boulder Lever) | Cần gỗ bật tảng đá trong lưới thừng. Chậm, nổ lan rộng. | 300 vàng · 60 sát thương · 3,5 giây/phát · tầm 560 · nổ lan 80 |
| Kỹ năng thời đại – **Mưa Đá Núi Lửa** | 18 tảng đá lửa rơi rải trên nửa sân địch trong 4,5 giây. | 60 sát thương mỗi tảng · bán kính 50 · hồi 75 giây · tốn 200 KN mỗi lần |

## 4. Đặc tả sprite sheet

### Animation

| Trạng thái | Frame | FPS | Lặp | Ghi chú |
|---|---:|---:|---|---|
| Idle | 4 | 8 | Có | Thở, nhún vai nhẹ, lông vũ và lông thú lay theo. |
| Walk | 8 | 12 | Có | Đơn vị lớn bước nặng. Wild Beast dùng nhịp phi 6 frame. |
| Attack | 6 | 12 | Không | Frame 4 là frame trúng đòn: sự kiện gây sát thương phát ra đúng frame này. |
| Hurt | 2 | 12 | Không | Chớp trắng 1 frame, lùi 2 px. |
| Death | 6 | 10 | Không | Giữ frame cuối 0,5 giây rồi mờ dần 0,4 giây. |
| Stomp (siêu lính) | 8 | 10 | Không | Frame 6 gây sát thương diện rộng và rung màn hình. |
| Roar (siêu lính) | 8 | 10 | Không | Buff kích hoạt ở frame 5. |

### Khung hình

| Lớp | Khung trong game | Concept (2×) | Đơn vị |
|---|---|---|---|
| Nhỏ | 128×128 | 256×256 | Stone Warrior, Tribal Hunter, Tribal Shaman |
| Vừa | 160×128 | 320×256 | Wild Beast |
| Lớn | 160×160 | 320×320 | Mammoth Guardian |
| Siêu lính | 320×256 | 640×512 | Mammoth King |

- Điểm neo: giữa đáy khung; chân cách đáy khung 8 px (16 px ở concept).
- Mỗi trạng thái là một hàng trong sprite sheet, frame xếp trái sang phải.
- Xuất thêm một sheet **mask màu phe** cùng kích thước để tô lại màu lúc chạy game (shader hoặc `ColorFilter`), tránh phải vẽ hai bộ sprite.

## 5. Việc tiếp theo

1. Duyệt concept 6 nhân vật.
2. Vẽ concept căn cứ, 2 tháp và hiệu ứng kỹ năng thời đại.
3. Thiết kế Thời 02 – Cổ Đại theo cùng bộ quy tắc.
4. Chuyển bảng chỉ số vào `assets/configs/` khi làm config loader.
