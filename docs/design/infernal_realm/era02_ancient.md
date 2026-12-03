# Địa Ngục · Thời 02 – Âm Phủ Cổ (Ancient Netherworld)

Trạng thái: **Concept v1, đã vào game.** Vị trí: thời thứ hai của Địa Ngục, cái bóng của Thời Cổ Đại ở Hạ Giới (xem `realm_overview.md`). Quy tắc phong cách chung giống Thời 01 (`era01_primordial.md`).

- Concept art (SVG, tỷ lệ 2×): `docs/design/infernal_realm/art/era02/`
- Concept sheet: `docs/design/infernal_realm/concept_sheet.html#era02`

## 1. Không khí và bảng màu

Âm Phủ đã thành một vương quốc: có thành xương, bến đò và đạo quân xương binh cầm giáo đồng như lính Cổ Đại trên trần. Giữa cõi là sông Vong Xuyên nước nhạt màu hồn ma, uống vào thì quên kiếp trước; cầu Nại Hà bằng đá vắt ngang sông. Lửa lùi lại thành đèn lồng; thứ phát sáng chính của thời này là **hồn ma oải hương**.

Hai chất riêng của Địa Ngục bắt đầu từ thời này:
- **Hồi sinh:** xương binh gục xuống sẽ ráp xương đứng dậy một lần.
- **Hút hồn:** một số đòn hồi máu cho kẻ đánh bằng một phần sát thương gây ra.

| Nhóm | Sáng | Tối |
|---|---|---|
| Xương | `#F2E7CF` | `#CDBB96` |
| Đồng xanh rỉ (giáo, mũ) | `#B08A4E` | `#7E5E30` |
| Đá đen thành quách | `#4B4248` | `#2F282D` |
| Vải liệm | `#D9CFC0` | `#AFA290` |
| Hồn ma, nước Vong Xuyên | `#E9E2FF` | `#B9A8E8` |
| Lửa đèn lồng | `#FF8A2B` (lõi `#FFD27A`) | `#E2401E` |
| Da Ngưu Đầu (trâu tro) | `#6E5A62` | `#4E3E45` |
| **Phe người chơi / đối phương** | `#2FB5A8` / `#D9483B` | `#1D7F77` / `#9C2B22` |

## 2. Sáu nhân vật

Chỉ số đi theo Thời 02 của Hạ Giới. Lính có hồi sinh hoặc hút hồn được bớt máu gốc để tổng sức bền tương đương.

| ID | Tên | Vai trò | Lớp | Giá | HP | Sát thương | Phòng thủ | Tốc chạy | Tốc đánh | Tầm |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| `bone_spearman` | Bone Spearman · Xương Binh Giáo Đồng | Cận chiến tiền tuyến | Nhỏ | 120 | 220 | 30 | 13 | 48 | 1,0 | 40 |
| `bone_archer` | Bone Archer · Cung Thủ Xương | Đánh xa | Nhỏ | 160 | 140 | 24 | 5 | 50 | 0,9 | 190 |
| `bone_chariot` | Bone Chariot · Xe Xương Chó Kéo | Đột kích tốc độ | Vừa | 220 | 290 | 38 | 12 | 108 | 1,0 | 30 |
| `soul_medium` | Soul Medium · Đồng Cốt Gọi Hồn | Hỗ trợ, phép tầm trung | Nhỏ | 240 | 160 | 16 | 6 | 42 | 0,7 | 150 |
| `ox_head_warden` | Ox-Head Warden · Ngưu Đầu Canh Ngục | Đỡ đòn hạng nặng | Lớn | 380 | 880 | 34 | 34 | 30 | 0,6 | 42 |
| `nai_ha_ferry` | Nai Ha Ferry · Đò Nại Hà | **Siêu lính** | Siêu lính | 1600 | 2600 | 95 | 32 | 18 | 0,35 | 70 |

### Bone Spearman – Xương Binh Giáo Đồng
- **Tính cách:** Không biết sợ vì đã chết một lần. Đi thành hàng, xương khua lách cách.
- **Silhouette:** Bộ xương cầm giáo đồng dài chĩa ngang, mũ đồng rỉ có mào, khiên tròn bằng xương chậu, hốc mắt có đốm hồn sáng.
- **Vùng màu phe:** Mào mũ, khố vải, mặt khiên.
- **Animation:** `biped_thrust`.
- **Kỹ năng – Hồi Cốt (Reassemble):** Lần đầu bị hạ, bộ xương đổ sụp rồi ráp lại sau 1,5 giây với 40% máu. Trong lúc ráp xương, nó không nhận sát thương và không đánh.

### Bone Archer – Cung Thủ Xương
- **Tính cách:** Gầy trơ xương, nhắm bằng hốc mắt trống, không bao giờ run tay.
- **Silhouette:** Khăn liệm quấn đầu có đuôi bay, cung xương cong, ống tên bằng đốt sống sau lưng.
- **Vùng màu phe:** Dải khăn, khố, quấn tay cầm cung.
- **Animation:** `biped_bow`, đạn `arrow`.
- **Kỹ năng – Tên Đoạt Hồn (Soulmark Arrow):** Mỗi phát thứ 4 là mũi tên lửa ma; mục tiêu bị đánh dấu, nhận thêm 25% sát thương từ mọi nguồn trong 4 giây.

### Bone Chariot – Xe Xương Chó Kéo
- **Tính cách:** Một chó ngục kéo chiếc xe đóng bằng xương sườn, xương binh lái xe vung lưỡi hái.
- **Silhouette:** Chó ngục bốn chân phía trước, xe hai bánh có nan bằng xương, người lái cầm lưỡi hái cong.
- **Vùng màu phe:** Vải khoác lưng chó, cờ đuôi nheo trên xe, khăn người lái.
- **Animation:** `chariot` (bộ phận `horse*` là con chó).
- **Kỹ năng – Xung Phong Hút Hồn (Soul Charge):** Đòn va chạm đầu tiên gây gấp đôi sát thương, hất lùi lính cỡ nhỏ và hồi cho xe 50% sát thương của đòn đó.

### Soul Medium – Đồng Cốt Gọi Hồn
- **Tính cách:** Bà đồng già đeo mặt nạ giấy, lắc chuông đồng gọi hồn về nhập vào quân mình.
- **Silhouette:** Áo dài thụng, mũ cao có tua giấy, tay cầm chuông đồng tỏa khói hồn, ma trơi nhỏ bay quanh.
- **Vùng màu phe:** Dải thắt lưng, tua mũ, dải buộc chuông.
- **Animation:** `biped_cast`, đạn `soulfire`.
- **Kỹ năng – Gọi Hồn (Soul Call):** Khi xuất hiện và mỗi 6 giây, mọi đồng minh trong bán kính 160 được hút hồn 30% trong 4 giây: mỗi đòn đánh trúng lính hồi máu bằng 30% sát thương gây ra.

### Ox-Head Warden – Ngưu Đầu Canh Ngục
- **Tính cách:** Cai ngục đầu trâu của Âm Phủ, to, chậm, đói hồn.
- **Silhouette:** Đầu trâu sừng cong lớn, vai u, khiên cửa ngục bằng gỗ đen đóng đinh, đinh ba đồng.
- **Vùng màu phe:** Đai lưng, vải choàng vai, hai dải trên khiên.
- **Animation:** `biped_shield`.
- **Kỹ năng – Nuốt Hồn (Devour Soul):** Mỗi đòn đánh trúng lính hồi máu bằng 40% sát thương gây ra.

### Nai Ha Ferry – Đò Nại Hà (siêu lính)
- **Quy tắc siêu lính:** 1.600 vàng, hồi triệu hồi 50 giây, mỗi phe tối đa 1.
- **Tính cách:** Con đò khổng lồ chở hồn qua sông Vong Xuyên, trôi trên hai xoáy nước ma. Lái đò là một bộ xương đội nón lá, mũi đò là đầu rồng xương.
- **Silhouette:** Thân đò dài cong, mái mui bằng xương sườn, đèn lồng treo, lái đò cầm sào ở đuôi, hồn ma ngồi trong khoang.
- **Vùng màu phe:** Cờ trên cột đèn, dải vải trên mui.
- **Animation:** `siege` (bộ phận `ram` là mũi đò đầu rồng húc tới, `archers` là hồn ma trong khoang, `wheelFront`/`wheelBack` là hai xoáy nước).
- **Kỹ năng:**
  - *Húc Mũi Rồng (Dragon Prow):* mỗi đòn thứ 3 nổ lan 120 phía trước và hất lùi 50.
  - *Đèn Dẫn Hồn (Guiding Lanterns):* mỗi 7 giây, khi có địch trong 320 phía trước, phóng 4 ngọn lửa ma vào 4 lính địch đầu hàng, mỗi ngọn 70 sát thương.

## 3. Nhà, súng/pháo và kỹ năng thời đại

| Thành phần | Thiết kế | Thông số |
|---|---|---|
| Nhà – **Thành Xương Nại Hà** | Tường đá đen, hàng rào xương, cổng vòm có sọ trâu trên đỉnh, hai cột đèn đá cháy lửa ma, cờ màu phe trên cột xương. Tầng xây thêm là sàn đá có lan can xương và đèn lồng. | Máu 1.600 · tầng 2: 200 vàng · tầng 3: 500 vàng |
| **Nỏ Sọ Trâu** (Ox-Skull Ballista) | Nỏ lớn gắn trên sọ trâu, dây gân. Mũi tên xuyên 2 mục tiêu. | 260 vàng · 55 sát thương · 2 giây/phát · tầm 560 |
| **Đèn Hồn** (Soul Lantern) | Đèn lồng đá treo trên giá, chiếu một luồng sáng hồn ma; giữ lâu trên một mục tiêu thì càng mạnh. | 380 vàng · 30 sát thương/giây · +15%/giây, tối đa +60% · tầm 440 |
| **Máy Bắn Sọ** (Skull Catapult) | Máy bắn đá bằng xương, ném sọ cháy lửa ma bay vòng cao. Chậm, nổ lan rộng. | 520 vàng · 90 sát thương · 4 giây/phát · tầm 620 · nổ lan 90 |
| Kỹ năng thời đại – **Sóng Vong Xuyên** (Tide of Oblivion) | Nước sông Vong Xuyên dâng thành sóng hồn ma cuốn từ nhà mình sang. Lính địch bị sóng cuốn qua nhận sát thương, bị đẩy lùi và choáng vì quên mất mình đang đánh ai. | 2 con sóng cách nhau 2 giây, tốc độ 900 · mỗi sóng 260 sát thương, đẩy lùi 50, choáng 0,8 giây · hồi 80 giây · tốn 500 KN mỗi lần. Vào một hàng 6 lính cùng thời: hạ 5, lấy 73% máu, hoàn lại 312% KN (Đoàn Chiến Xa của Hạ Giới: 5 · 72% · 312%). Hai sóng cách nhau đủ lâu để xương binh vừa ráp xương bị sóng sau đánh tiếp |

## 4. Nền chiến trường

Kiểu nền mới `netherRiver`: trời tím đen chuyển hồng tro, núi đá đen xa, sông Vong Xuyên màu oải hương chảy ngang sau đồi với đốm hồn trôi, cầu đá Nại Hà vòng cung, cổng tam quan bằng xương và cây chết. Đất xám tím, cỏ khô bạc màu. Hạt hồn ma oải hương bay lên.

## 5. Khung hình

| Lớp | Khung trong game | Concept (2×) | Đơn vị | Bộ animation |
|---|---|---|---|---|
| Nhỏ | 128×128 | 256×256 | Bone Spearman, Bone Archer, Soul Medium | `biped_thrust`, `biped_bow`, `biped_cast` |
| Vừa | 160×128 | 320×256 | Bone Chariot | `chariot` |
| Lớn | 160×160 | 320×320 | Ox-Head Warden | `biped_shield` |
| Siêu lính | 320×256 | 640×512 | Nai Ha Ferry | `siege` |

Bộ phận trong rig đặt tên giống quân Hạ Giới dùng cùng bộ animation (Lính Giáo Đồng, Cung Thủ Đồng, Chiến Xa, Thầy Tế Mặt Trời, Vệ Binh Thành Lũy, Tháp Công Thành).
