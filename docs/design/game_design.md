# Project Evolution – Game Design Document

Phiên bản: **0.2** (2026-11-26). Tài liệu này là nguồn chuẩn cho thiết kế game. Chỗ nào khác với master prompt ban đầu thì theo tài liệu này.

## 0. Thay đổi so với master prompt

| Master prompt | Hiện tại |
|---|---|
| Realm là vùng đất chơi lần lượt, mỗi realm một bộ lính | **Realm = bản đồ.** Mỗi realm có một chuỗi **7 thời**, người chơi tiến hóa qua các thời **ngay trong một trận** |
| 5 lính và 1 boss mỗi realm | **Mỗi thời có 6 nhân vật:** 5 lính thường và 1 siêu lính, cả hai phe đều triệu hồi được |
| Không có tài khoản, không có backend | **Có đăng nhập Google, lưu dữ liệu trên server, có website quản lý người dùng.** Vẫn chơi offline được |
| Nâng cấp vĩnh viễn 3 nhánh, tối đa level 5 | **Đang để mở**, chờ chốt thiết kế |

Game dùng cơ chế thể loại "tiến hóa qua các thời đại" (lấy cảm hứng từ Age of War), nhưng tên, nhân vật, hình ảnh, âm thanh, chỉ số và giao diện đều là của Project Evolution.

## 1. Cấu trúc nội dung

```text
Realm (bản đồ)
└── 7 Era (thời), theo thứ tự
    ├── 5 lính thường
    ├── 1 siêu lính
    ├── Tháp phòng thủ của thời
    ├── 1 kỹ năng thời đại
    └── Hình dạng căn cứ của thời
Stage (màn chơi) → chọn 1 realm + AI + điều kiện riêng
```

Số thời mỗi realm và số nhân vật mỗi thời đọc từ cấu hình, không viết cứng trong code. Mặc định là 7 thời và 5 + 1 nhân vật.

### Realm 01 – Hạ Giới (Mortal Realm) · bản đồ đầu tiên

| # | Thời | Chủ đề | Trạng thái thiết kế |
|---|---|---|---|
| 01 | Nguyên Thủy | Đồ đá, bộ lạc, thú hoang, ma mút | Xong và đã vào game |
| 02 | Cổ Đại | Đồng thau, chiến xa, tín ngưỡng mặt trời | Xong và đã vào game |
| 03 | Trung Cổ | Thép, hiệp sĩ, pháo đài, huy hiệu chim ưng bạc | Xong và đã vào game (`mortal_realm/era03_medieval.md`) |
| 04 | Thuốc Súng | Súng hỏa mai, đại bác, cảng biển, hoa gió la bàn | Xong và đã vào game (`mortal_realm/era04_gunpowder.md`) |
| 05 | Công Nghiệp | Máy hơi nước, xe bọc thép đời đầu, nhà máy, bánh răng | Xong và đã vào game (`mortal_realm/era05_industrial.md`) |
| 06 | Hiện Đại | Bộ binh, xe tăng, trực thăng, ngoại ô thành phố | Xong và đã vào game (`mortal_realm/era06_modern.md`) |
| 07 | Tương Lai | Rô-bốt, drone, mech, vũ khí năng lượng, siêu đô thị | Xong và đã vào game (`mortal_realm/era07_future.md`) |

### Các realm sau này

Thiên Giới, Địa Ngục và các bản đồ khác, mỗi bản đồ có chuỗi 7 thời và bộ nhân vật riêng hợp với chủ đề.

**Bản đồ khu vực đã có trong game** (đảo nổi trên trời, xem `world/realm_map.md`):
- Hạ Giới chơi được: đảo cỏ xanh ở giữa trời, trên đảo là con đường 7 thời từ lều da tới tháp tương lai.
- Địa Ngục (đảo bazan đen ở thấp, điện đen, Quỷ Môn Quan, sông và thác dung nham, xích sắt) đã mở: Âm Phủ tiến hóa song song với loài người, mỗi thời ở Hạ Giới in một cái bóng xuống dưới. Cả 7 thời đã thiết kế và vào game: Hồng Hoang Ngục, Âm Phủ Cổ, Thập Điện, Hỏa Ngục, Lò Luyện Ngục, Ngục Thép, Vực Hư Không (trận chính "Bóng Lửa Bảy Thời" và 7 thử thời). Từ Thời 03, quân có chỉ số như thời Hạ Giới cùng số để trận giữ nhịp đã cân. Từ Thời 02 có hai chất riêng: hồi sinh (xương binh ráp xương đứng dậy một lần) và hút hồn (đòn đánh hồi máu cho kẻ đánh). Xem `infernal_realm/realm_overview.md`.
- Thiên Giới (đảo cẩm thạch vân vàng trên mây cao, cung điện mái vàng, Thiên Môn, chùa tháp, đào tiên) đã hiện trên bản đồ nhưng bị khóa "Sắp ra mắt", chưa thiết kế thời nào.
- Thêm realm mới chỉ cần sửa config (`realms.json`, các thời, lính, súng/pháo, một trận chính), không phải sửa code.

Khối lượng nội dung cho mỗi realm: 42 nhân vật, khoảng 14 tháp, 7 căn cứ, 7 kỹ năng thời đại.

## 2. Vòng lặp trong trận

1. Hai căn cứ hai đầu chiến trường, cả hai phe bắt đầu ở Thời 01.
2. Người chơi dùng **Battle Gold** để triệu hồi lính (xuất hiện ngay, không có hàng đợi huấn luyện; mỗi loại lính có thời gian hồi triệu hồi ngắn để chống spam).
3. Lính tự đi, tự tìm mục tiêu, tự đánh.
4. Hạ lính địch và gây sát thương lên căn cứ địch sẽ được **vàng** và **kinh nghiệm (XP)**.
5. Đủ XP thì bấm **Tiến hóa** để lên thời tiếp theo:
   - Lính, siêu lính, tháp và kỹ năng thời đại đổi sang bộ của thời mới.
   - Căn cứ đổi hình dạng, máu tối đa tăng, máu hiện tại tăng theo cùng tỷ lệ.
   - Lính và tháp đang có trên sân vẫn giữ nguyên tới khi chết hoặc bị bán.
6. AI đối phương cũng kiếm XP và tự tiến hóa. **AI luôn lên đời trước người chơi:** khi thanh XP của người chơi đầy tới một mốc theo độ khó (Dễ 95%, Thường 85%, Khó 70%, Ác Mộng 50%) mà AI chưa ở thời cao hơn, AI lên thời ngay, không cần XP của nó. Người chơi luôn phải đánh một khoảng thời gian khi đối phương đã mạnh hơn một thời. AI không bao giờ đi trước quá một thời (riêng Ác Mộng được hai).
7. Phá hủy căn cứ đối phương thì thắng, căn cứ mình bị phá thì thua.

### Nguồn vàng và XP (đã cân bằng qua trọn trận 7 thời, xem ARCHITECTURE.md mục 11)

| Nguồn | Vàng | XP |
|---|---|---|
| Thu nhập thụ động | theo thời của phe: 3 · 7 · 12 · 20 · 34 · 55 · 89 mỗi giây (Thời 01 → 07) | — |
| Hạ một lính địch | 60% giá triệu hồi của lính đó | 2 × giá triệu hồi của lính đó |
| Gây sát thương lên căn cứ địch | — | 0,5 mỗi điểm sát thương |
| Hạ siêu lính địch | 60% giá | 2 × giá |

- Vàng khởi đầu: 175.
- XP cần để lên thời (Thời 1→2 … 6→7): 1.000 · 2.500 · 5.000 · 9.000 · 15.000 · 24.000.
- Máu căn cứ Thời 01: 1.000, mỗi thời sau +60%.
- Phòng thủ: sát thương nhận = đòn × K / (K + phòng thủ), K theo thời của lính bị đánh (50, mỗi thời ×1,6), nên phòng thủ có cùng sức nặng ở mọi thời.
- Nhịp trận chính ở độ khó Thường với người chơi chăm chú: mỗi thời khoảng 2–2,5 phút, vào Thời 07 ở phút 15–17, thắng ở phút 21–27.

Tất cả con số nằm trong `assets/configs/`, domain service đọc từ đó, không nằm trong UI.

### Lính thường

5 loại mỗi thời, có vai trò rõ ràng: cận chiến rẻ, đánh xa, tốc độ, hỗ trợ, đỡ đòn. Mỗi loại có một kỹ năng đặc trưng.

### Siêu lính

- 1 loại mỗi thời, giá cao (khoảng 4–5 lần lính đắt nhất thời đó), thời gian hồi dài.
- Mỗi phe chỉ có tối đa 1 siêu lính trên sân.
- Có 2 kỹ năng riêng, thay đổi cục diện nhưng không tự thắng trận.
- To lớn nhưng không chặn đường: lính thường cùng phe đi lọt qua chân siêu lính lên trước, siêu lính đỡ đòn và bắn từ phía sau.

### Nhà nhiều tầng và súng/pháo

- Nhà có tầng trệt và xây thêm được tối đa 2 tầng (200 và 500 vàng). Mỗi tầng có một ban công phía trước để lắp một súng/pháo, nên tối đa 3 súng/pháo.
- Mỗi thời có **3 loại** súng/pháo, mỗi loại một cách đánh: bắn nhanh một mục tiêu, nổ lan, xuyên nhiều mục tiêu, hoặc tia nóng dần.
- Súng/pháo tự bắn lính địch đầu hàng khi vào tầm; không bắn căn cứ.
- Bán súng/pháo thì nhận lại 50% giá. Súng/pháo thời cũ vẫn bắn được sau khi tiến hóa.
- Cấu hình ở `assets/configs/turrets.json`; luật tầng ở `battle_rules.json` (`turretSlotCosts`).

### Kỹ năng thời đại

- 1 kỹ năng diện rộng mỗi thời, người chơi bấm để kích hoạt.
- Mở sau 30 giây đầu trận, thời gian hồi khoảng 60–90 giây.
- Mỗi lần dùng tốn một phần kinh nghiệm đang tích để lên thời sau, khoảng 20% thanh XP của thời (Thời 01: 200 KN, Thời 02: 500, Thời 03: 1.000, Thời 04: 1.800, Thời 05: 3.000, Thời 06: 4.800, Thời 07: 7.600). Chưa đủ KN thì không dùng được. Người chơi phải chọn giữa giải vây ngay hay để dành KN lên thời sớm hơn. AI theo cùng luật.
- Tiến hóa thì đổi sang kỹ năng mới; thời gian hồi đang chạy được giữ nguyên.

### Căn cứ

Mỗi thời có hình dạng căn cứ riêng (ví dụ Thời 01 là trại gỗ có hàng rào cọc, lều da và đống lửa). Vị trí đặt tháp cố định giữa các thời để tháp không bị mất khi tiến hóa.

## 3. Màn chơi và độ khó

- **Hai chế độ chơi:**
  - **Trận đấu:** trận chính của realm, đầy đủ 7 thời, bắt đầu ở Thời 01. Đây là cách chơi chính.
  - **Thử thời:** bắt đầu thẳng ở một thời tự chọn, để làm quen quân và công trình của thời đó. Vẫn tiến hóa tiếp được.
- Sau này trận chính sẽ có nhiều màn (đổi AI, điều kiện đặc biệt, độ khó, số sao).
- Các màn khác nhau ở: realm (bản đồ), kiểu AI (phòng thủ, cân bằng, hung hãn, ưu tiên tiến hóa) và điều kiện đặc biệt.
- Ví dụ điều kiện đặc biệt: AI bắt đầu ở Thời 02; giới hạn thời gian; người chơi không được xây tháp; vàng khởi đầu thấp; một loại lính bị cấm.
- Kết quả màn có số sao (ví dụ thắng, thắng trước X phút, căn cứ còn trên Y% máu).
- 4 độ khó giữ như master prompt (Easy, Normal, Hard, Nightmare). Ngoài máu và sát thương địch, độ khó còn ảnh hưởng tới thu nhập của AI, tốc độ AI tiến hóa, mốc AI lên đời trước người chơi (`aiEvolveLeadAt`), thời điểm AI dùng siêu lính và kỹ năng thời đại, và chất lượng quyết định của AI.

## 4. Tiến trình dài hạn và tài khoản

### Giữ nguyên

- Mở khóa màn chơi, số sao, thống kê người chơi.
- Vàng thưởng dài hạn sau trận (Realm Gold), công thức theo master prompt.

### Đang để mở

- Hệ thống nâng cấp vĩnh viễn (nâng cấp gì, theo lính hay theo thời, chi phí ra sao).

### Tài khoản và lưu trữ

- **Chơi được ngay ở chế độ khách, không cần mạng.** Dữ liệu lưu cục bộ bằng Drift + SQLite.
- **Đăng nhập Google** để gắn dữ liệu vào tài khoản và đồng bộ lên server; đổi máy không mất tiến trình.
- Khi đăng nhập lần đầu, dữ liệu khách trên máy được gộp vào tài khoản.
- Đồng bộ khi có mạng; khi mất mạng vẫn chơi bình thường và đồng bộ lại sau.
- Phần thưởng tính ở máy khách trong bản đầu, server kiểm tra hợp lệ cơ bản (giới hạn vàng mỗi trận, thời gian trận hợp lý) để hạn chế gian lận. Sau này có thể chuyển việc tính thưởng lên server.
- **Xóa tài khoản:** bắt buộc có trong app và trên web, vì Google Play yêu cầu với ứng dụng cho phép tạo tài khoản.

### Website quản lý

- Đăng nhập dành cho admin.
- Tìm kiếm người chơi, xem tiến trình, thống kê, lịch sử trận.
- Khóa hoặc mở khóa tài khoản, reset tiến trình, xử lý yêu cầu xóa tài khoản.
- Thống kê tổng quan: số người chơi, tỷ lệ thắng theo màn, thời nào AI hay thắng (phục vụ cân bằng).

### Backend: cần chốt

| Phương án | Ưu điểm | Nhược điểm |
|---|---|---|
| **Supabase** (đề xuất) | Postgres khớp với bảng SQLite cục bộ nên đồng bộ đơn giản; đăng nhập Google; phân quyền theo dòng (RLS); website admin truy vấn SQL dễ | Gói miễn phí tạm dừng project nếu bỏ không quá 1 tuần |
| **Firebase** | Đăng nhập Google trên Flutter rất phổ biến; Firestore có cache offline; Firebase Hosting cho web admin | Dữ liệu dạng document, báo cáo và thống kê cho web admin khó hơn; Cloud Functions cần gói trả theo dùng |

## 5. Lộ trình cập nhật

| Giai đoạn | Nội dung | Trạng thái |
|---|---|---|
| 1. Nền tảng | Flutter + Flame, màn ngang, menu, điều hướng, chiến trường tạm | Xong (xem `docs/ARCHITECTURE.md`) |
| 2. Chiến đấu cốt lõi | Lính, di chuyển, combat, căn cứ, thắng thua | Xong: animation cutout cho 12 nhân vật, nhịp đòn có vung tay, nhà xây tầng, 6 súng/pháo, AI địch cơ bản (ra quân và xây tháp). Kỹ năng riêng của 12 lính làm ở giai đoạn 3 |
| 3. Vòng tiến hóa | XP, tiến hóa, căn cứ theo thời, tháp, kỹ năng thời đại, AI tiến hóa | Xong: XP từ hạ lính và đánh nhà, tiến hóa trong trận (đổi roster, nhà, súng/pháo, kỹ năng; giữ tỷ lệ máu), 7 kỹ năng thời đại, AI theo 4 profile biết tiến hóa, dùng kỹ năng và luôn lên đời trước người chơi; kỹ năng riêng của 42 lính (`skills.json`). Trận chính đi đủ Thời 01 → 07 và dừng ở thời cuối |
| 4. Nội dung Hạ Giới | Thiết kế và vẽ Thời 03–07 | Xong: đủ 7 thời (6 nhân vật, nhà, 3 súng/pháo, kỹ năng thời đại, kỹ năng lính, nền chiến trường riêng mỗi thời); trận chính 7 thời, chế độ Thử Thời và bản đồ khu vực |
| 5. Tiến trình offline | Màn chơi, độ khó, kết quả, Drift | Chưa |
| 6. Online | Đăng nhập Google, đồng bộ, website quản lý, xóa tài khoản | Chưa |
| 7. Hoàn thiện | Animation, hiệu ứng, âm thanh, tối ưu, kiểm thử | Chưa |
| Sau này | Realm mới: Thiên Giới, Địa Ngục… | Địa Ngục xong đủ 7 thời (42 nhân vật, 7 nhà, 21 súng/pháo, 7 kỹ năng thời đại, 7 nền). Thiên Giới chưa làm |

## 6. Câu hỏi còn mở

1. Thiết kế nâng cấp vĩnh viễn.
2. Chọn Supabase hay Firebase.
3. Công nghệ cho website quản lý (Flutter Web để dùng chung model Dart, hay một web framework riêng).
