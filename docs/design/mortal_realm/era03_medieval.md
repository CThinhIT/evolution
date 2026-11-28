# Hạ Giới · Thời 03 – Trung Cổ (Age of Steel)

Trạng thái: **Concept v1**. Đã chốt hình khối, màu, tỷ lệ, chỉ số khởi điểm và kỹ năng cho 6 nhân vật, nhà, 3 súng/pháo và kỹ năng thời đại. Đã vẽ concept có khung xương và đưa vào game. Chưa phải sprite cuối.

Vị trí trong game: thời thứ ba trong 7 thời của Realm 01 – Hạ Giới (xem `docs/design/game_design.md`). Quy tắc phong cách chung (nét, đổ bóng, lớp màu phe, hướng nhìn, khung hình) giống Thời 01, xem `era01_primitive.md`.

- Concept art (SVG, tỷ lệ 2×): `docs/design/mortal_realm/art/era03/`
- Concept sheet chung cho các thời: `docs/design/mortal_realm/concept_sheet.html#era03`

## 1. Chủ đề

Thép rèn, đá xám và hội hiệp sĩ. Quân đội có giáp kim loại, ngựa chiến và công trình công thành; chiến tranh xoay quanh pháo đài. Bản sắc riêng của thời này là **huy hiệu chim ưng bạc**: hình chim ưng dang cánh xuất hiện trên áo khoác giáp, khiên, cờ đuôi nheo, mũ hiệp sĩ và cờ trên Tháp Công Thành. Kỹ năng thời đại cũng là một đàn chim ưng thép.

So với hai thời trước: Thời 01 là lửa và đá thô, Thời 02 là đồng thau và mặt trời, Thời 03 là thép lạnh và bạc. Màu chủ đạo chuyển từ nâu/vàng sang xám thép, đá và vải len, để người chơi nhận ra ngay đã lên thời mới.

### Bảng màu Thời 03

| Nhóm | Sáng | Tối |
|---|---|---|
| Da người | `#E7A374` | `#C47F55` |
| Thép | `#A9B2BC` (sáng `#D6DCE2`) | `#6E7782` |
| Đá pháo đài | `#B9B2A4` | `#8C8577` |
| Vải len, áo độn | `#D9C7A3` | `#B39F78` |
| Da thuộc | `#8E5B34` | `#6A4124` |
| Ngựa xám đốm | `#C9C4BC` | `#9A948A` |
| Gỗ | `#A06C3E` | `#74492A` |
| Vàng huy hiệu | `#E2B24A` | `#F2D27A` |
| Bạc chim ưng | `#F4F1EA` | `#D6DCE2` |
| **Phe người chơi / đối phương** | `#2FB5A8` / `#D9483B` | `#1D7F77` / `#9C2B22` |

## 2. Sáu nhân vật

Chỉ số là **giá trị khởi điểm**, mạnh hơn Thời 02 khoảng 1,6–1,8 lần, giống bước nhảy từ Thời 01 lên Thời 02.

| ID | Tên | Vai trò | Lớp | Giá | HP | Sát thương | Phòng thủ | Tốc chạy | Tốc đánh | Tầm |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| `steel_swordsman` | Steel Swordsman · Kiếm Sĩ Thép | Cận chiến tiền tuyến | Nhỏ | 200 | 440 | 50 | 24 | 46 | 1,0 | 34 |
| `longbowman` | Longbowman · Cung Thủ Trường Cung | Đánh xa | Nhỏ | 260 | 230 | 38 | 8 | 50 | 0,8 | 240 |
| `lance_knight` | Lance Knight · Kỵ Sĩ Thương | Đột kích tốc độ | Vừa | 360 | 520 | 60 | 22 | 100 | 0,9 | 44 |
| `bell_monk` | Bell Monk · Tu Sĩ Chuông | Hỗ trợ, phép tầm trung | Nhỏ | 300 | 260 | 22 | 10 | 42 | 0,7 | 150 |
| `bulwark_knight` | Bulwark Knight · Hiệp Sĩ Giáp Gai | Đỡ đòn hạng nặng | Lớn | 560 | 1500 | 52 | 50 | 30 | 0,6 | 44 |
| `siege_tower` | Siege Tower · Tháp Công Thành | **Siêu lính** | Siêu lính | 2600 | 4200 | 150 | 46 | 16 | 0,3 | 70 |

### Steel Swordsman – Kiếm Sĩ Thép
- **Tính cách:** Lính chuyên nghiệp ăn lương, gọn gàng, chém dứt khoát. Không nói nhiều, chỉ hỏi "đánh ai".
- **Silhouette:** Mũ chóp có thanh che mũi và chùm lông màu phe, giáp lưới, áo khoác giáp màu phe có chim ưng bạc, khiên diều treo tay sau, kiếm thẳng.
- **Vùng màu phe:** Chùm lông mũ, áo khoác giáp, viền khiên.
- **Kỹ năng – Nhát Xẻ Giáp (Armor Breaker):** Mỗi đòn thứ 3 chém xuyên giáp, bỏ qua toàn bộ phòng thủ của mục tiêu.

### Longbowman – Cung Thủ Trường Cung
- **Tính cách:** Thợ săn làng quê được gọi nhập ngũ, kiên nhẫn, bắn xa hơn bất kỳ ai.
- **Silhouette:** Mũ trùm đầu có đuôi dài màu phe, cây cung cao hơn cả người, áo độn, bao tên bên hông.
- **Vùng màu phe:** Mũ trùm và đuôi mũ, lông đuôi tên, dây quấn tay cầm cung.
- **Kỹ năng – Loạt Tên Cao (Arcing Volley):** Mỗi phát thứ 3 bắn vồng lên cao rồi rơi xuống, đánh lan bán kính 50 quanh mục tiêu.

### Lance Knight – Kỵ Sĩ Thương
- **Tính cách:** Hiệp sĩ trẻ háo danh, chỉ thích lao vào chỗ đông địch nhất.
- **Silhouette:** Ngựa xám đốm khoác vải màu phe, hiệp sĩ mũ kín có chùm lông, thương dài chĩa thẳng về trước, khiên nhỏ có chim ưng.
- **Vùng màu phe:** Vải khoác ngựa, chùm lông mũ, cờ đuôi nheo trên thương, mặt khiên.
- **Kỹ năng – Cú Đâm Thương (Lance Charge):** Đòn đầu tiên mỗi khi lao vào trận gây 220% sát thương và làm choáng mục tiêu 1 giây. Đòn này nạp lại sau 3 giây không đánh (ví dụ khi đối thủ chết và kỵ sĩ phi tới mục tiêu mới).
- Khác với Chiến Xa (xung phong một lần, hất lùi), kỵ sĩ xung phong lặp lại mỗi lần đổi mục tiêu và khóa mục tiêu bằng choáng.

### Bell Monk – Tu Sĩ Chuông
- **Tính cách:** Tu sĩ hiền lành đi cùng đoàn quân, tin rằng tiếng chuông xua được sợ hãi.
- **Silhouette:** Áo chùng nâu thắt dây, cạo đỉnh đầu, gậy treo chuông đồng lớn, dải khăn màu phe trên vai.
- **Vùng màu phe:** Dải khăn choàng vai, dây thắt lưng, nơ buộc chuông.
- **Kỹ năng – Chuông Thanh Tẩy (Cleansing Bell):** Mỗi 5 giây gióng chuông: đồng minh trong bán kính 150 hồi 18 HP và được gỡ bỏ choáng và cháy.
- Đối trọng cho các kỹ năng choáng và đốt của đối phương (Đập Đá, Tên Lửa, Cú Đâm Thương, Đàn Ưng Thép).

### Bulwark Knight – Hiệp Sĩ Giáp Gai
- **Tính cách:** Lão hiệp sĩ canh cổng thành, đứng yên như tường, ai đánh vào cũng tự chuốc đau.
- **Silhouette:** Giáp tấm dày phủ gai, mũ kín hình xô, khiên tháp có gai và chim ưng, chùy gai, áo choàng màu phe.
- **Vùng màu phe:** Áo choàng, dải trên khiên, váy giáp.
- **Kỹ năng – Giáp Gai (Thorn Plate):** Mỗi khi bị đánh cận chiến, phản lại 30% sát thương thật sự nhận vào lên kẻ đánh (bỏ qua phòng thủ). Không phản đòn đánh xa.

### Siege Tower – Tháp Công Thành (siêu lính)
- **Quy tắc siêu lính:** 2.600 Battle Gold, hồi triệu hồi 55 giây, mỗi phe tối đa 1 trên sân.
- **Tính cách:** Tòa tháp gỗ bọc thép do cả một đội thợ đẩy, mặt trước có búa phá thành đầu thép, trên đỉnh là tổ cung thủ. Chậm nhất trận nhưng là nỗi sợ của mọi bức tường.
- **Silhouette:** Tháp gỗ cao ba tầng trên hai bánh lớn, tấm thép tán đinh, búa phá thành treo dây xích phía trước, chòi cung thủ có lỗ châu mai, cờ chim ưng trên nóc.
- **Vùng màu phe:** Cờ trên nóc, tấm vải che chòi cung thủ, dải sơn trên búa.
- **Kỹ năng:**
  - *Búa Phá Thành (Battering Ram):* đòn đánh vào căn cứ gây gấp đôi sát thương. Đây là kỹ năng duy nhất tới nay được tác dụng lên căn cứ, vì đó là việc của tháp công thành.
  - *Cung Thủ Trên Tháp (Tower Archers):* mỗi 3 giây, chòi trên nóc bắn 3 mũi tên vào tối đa 3 lính địch trong 340 phía trước, mỗi mũi 36 sát thương.

### Ghi chú triển khai kỹ năng

Số liệu chuẩn ở `assets/configs/skills.json`.

- **Nhát Xẻ Giáp:** đòn thứ 3, 6, 9… vào lính. Đòn đánh vào căn cứ không tính.
- **Loạt Tên Cao:** đánh lan dùng chung cơ chế với Dậm Đất; mục tiêu chính cũng nằm trong vùng lan.
- **Cú Đâm Thương:** "3 giây không đánh" tính từ đòn gần nhất vào lính; lúc mới triệu hồi đòn đã sẵn.
- **Chuông Thanh Tẩy:** gỡ choáng và cháy ngay cả khi lính đầy máu; vòng sáng chỉ hiện khi có người được hồi hoặc được gỡ hiệu ứng. Tu sĩ bị choáng thì không gióng chuông được.
- **Giáp Gai:** phản theo máu thật sự mất (sau khiên, sau thế thủ); sát thương phản tính cho phe hiệp sĩ (mạng hạ, vàng, XP). Sát thương phản không kích hoạt Giáp Gai của bên kia, nên hai hiệp sĩ đánh nhau không phản qua lại vô hạn.
- **Búa Phá Thành:** nhân sau buff tăng sát thương.
- **Cung Thủ Trên Tháp:** tên là đòn đánh xa (Tường Đồng chặn được, Thân Đồng giảm được); chọn các lính địch đứng đầu hàng trước.

## 3. Nhà, súng/pháo và kỹ năng thời đại

Concept: `art/era03/base_ground.svg`, `base_floor.svg`, `turret_*.svg`. Số liệu chuẩn ở `assets/configs/turrets.json` và `abilities.json`.

| Thành phần | Thiết kế | Thông số khởi điểm |
|---|---|---|
| Nhà – **Pháo Đài Đá** | Tháp canh đá xám, tường răng cưa, cổng song sắt kéo lên, lỗ châu mai, cờ đuôi nheo chim ưng màu phe. Xây thêm tối đa 2 tầng đá có ban công gỗ viền thép. | Máu 2.560 · tầng 2: 200 vàng · tầng 3: 500 vàng |
| **Nỏ Liên Hoàn** (Repeating Arbalest) | Nỏ thép trên chân đá có hộp tên phía trên, bắn liên tục một mục tiêu. | 420 vàng · 34 sát thương · 0,7 giây/phát · tầm 520 |
| **Nỏ Thương Lớn** (Great Ballista) | Nỏ gỗ khổng lồ bọc thép bắn mũi thương dài, xuyên một hàng lính. | 620 vàng · 110 sát thương · 2,6 giây/phát · tầm 640 · xuyên 3 mục tiêu |
| **Máy Bắn Đối Trọng** (Trebuchet) | Khung gỗ cao, đầu kia là thùng đối trọng đá. Chậm nhất, xa nhất, nổ lan rộng nhất. | 820 vàng · 160 sát thương · 5 giây/phát · tầm 760 · nổ lan 110 |
| Kỹ năng thời đại – **Đàn Ưng Thép** (Steel Falcons) | 12 chim ưng thép lao từ trời xuống, mỗi con nhắm một lính địch đứng đầu hàng (ít lính hơn thì vòng lại từ lính đầu). | 12 chim · 340 sát thương và choáng 1 giây mỗi cú · rải trong 2 giây · hồi 85 giây · tốn 1.000 KN mỗi lần |

## 4. Animation riêng của Thời 03

Các trạng thái chung (Idle, Walk, Attack, Hurt, Death) và quy tắc khung hình giống Thời 01. Trong game dùng animation cutout (`assets/configs/animations.json`):

| Nhân vật | Bộ animation | Ghi chú |
|---|---|---|
| Kiếm Sĩ Thép | `biped_swing` | Chém từ trên xuống |
| Cung Thủ Trường Cung | `biped_bow` | Kéo dây, mũi tên biến mất khi bắn |
| Kỵ Sĩ Thương | `cavalry` (mới) | Ngựa phi; đòn đánh là cú đâm thương, cả người và ngựa lao tới |
| Tu Sĩ Chuông | `biped_cast` | Vung gậy chuông, vầng sáng chuông nháy |
| Hiệp Sĩ Giáp Gai | `biped_shield` | Đập chùy, khiên đẩy tới |
| Tháp Công Thành | `siege` (mới) | Bánh xe lăn, tháp lắc nhẹ; đòn đánh là búa phá thành giật lùi rồi nện tới |

| Lớp | Khung trong game | Concept (2×) | Đơn vị |
|---|---|---|---|
| Nhỏ | 128×128 | 256×256 | Steel Swordsman, Longbowman, Bell Monk |
| Vừa | 160×128 | 320×256 | Lance Knight |
| Lớn | 160×160 | 320×320 | Bulwark Knight |
| Siêu lính | 320×256 | 640×512 | Siege Tower |

## 5. Việc tiếp theo

1. Duyệt concept 6 nhân vật, nhà và súng/pháo.
2. ~~Cân bằng chỉ số Thời 01–03 sau khi chơi thử.~~ Xong cùng lượt cân bằng trọn trận 7 thời, xem `docs/ARCHITECTURE.md` mục 11.
3. ~~Thiết kế Thời 04 – Thuốc Súng.~~ Xong, xem `era04_gunpowder.md`.
