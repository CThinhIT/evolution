# Bản đồ khu vực: đảo nổi

Màn chọn khu vực là một bầu trời có các hòn đảo nổi. Mỗi đảo là một realm. Vị trí của đảo nói lên vũ trụ của game:

- Thiên Giới ở trên cao, trong ánh vàng.
- Hạ Giới ở giữa, trong trời xanh.
- Địa Ngục ở thấp, sát biển mây được vực sâu bên dưới hắt đỏ lên.

Từ trái sang phải là thứ tự realm, nối bằng một đường chấm như lộ trình hành trình.

Ảnh tham khảo của người chơi (đảo nổi có cỏ, đá treo, cầu dây) chỉ để lấy cảm hứng cho dạng đảo. Mọi đảo đều vẽ mới theo chủ đề riêng của game.

## Nguồn art

| File | Ảnh trong game | Nội dung |
|---|---|---|
| `art/island_mortal.svg` | `assets/images/world/island_mortal.png` | Hạ Giới |
| `art/island_celestial.svg` | `assets/images/world/island_celestial.png` | Thiên Giới |
| `art/island_infernal.svg` | `assets/images/world/island_infernal.png` | Địa Ngục |

- Mọi đảo vẽ trên cùng khung 1000×800 và không cắt viền khi xuất (`python tools/build_art.py world`), nên trong game chỉ cần đặt cùng một khung cho mọi đảo.
- Mặt trên của đảo là một hình bầu dục tâm (500, 330), rộng 820, cao 208. Dưới đó là dải vách đá rồi phần đá treo nhọn dần xuống dưới.
- Nét vẽ giống art trong trận: màu phẳng, ít gradient, viền mực `#2A1B12`.

## Từng đảo

**Hạ Giới:**
- Đảo cỏ xanh, đá nâu có vân lớp, rễ và dây leo rủ xuống. Một hồ nhỏ tràn ra mép thành thác nước tan vào mây.
- Trên đảo có con đường đất đi qua 7 thời, từ trái sang phải:

  | Thời | Công trình |
  |---|---|
  | 01 | Lều da và đống lửa |
  | 02 | Kim tự tháp bậc có đĩa mặt trời |
  | 03 | Lâu đài có tháp nhọn cắm cờ |
  | 04 | Hải đăng và khẩu đại bác |
  | 05 | Nhà máy mái răng cưa, ống khói nhả khói |
  | 06 | Tháp kính |
  | 07 | Tháp tương lai có vòng sáng tím |

**Thiên Giới:**
- Đảo cẩm thạch trắng có vân vàng, mây quấn hai đầu và dưới đáy, pha lê xanh nhạt treo dưới đáy, hai dòng ánh sáng vàng đổ xuống từ mép.
- Trên đảo:
  - Cung điện hai tầng mái vàng trên thềm cẩm thạch, có vòng hào quang phía sau.
  - Thiên Môn: cổng cột son mái vàng.
  - Chùa tháp 5 tầng.
  - Sân cẩm thạch viền vàng.
  - Cây đào tiên nở hoa.

**Địa Ngục:**
- Đảo bazan đen lởm chởm, dưới đáy có nhiều gai nhọn. Các khe nứt dung nham phát sáng từ bên trong. Hai sợi xích sắt treo xuống vực.
- Trên đảo:
  - Hồ dung nham dưới chân điện đen của Diêm Vương: hai tầng mái cong có sừng, tháp kim đen, hai tháp nhọn hai bên.
  - Hai dòng dung nham chảy ra mép thành thác.
  - Quỷ Môn Quan: hai cột đá đen nứt lửa, giữa là cổng xoáy lửa.
  - Lò lửa và mảnh hắc diện thạch.

## Trong game

- **Chuyển động:** đảo nhấp nhô, mỗi đảo một pha.
- **Hiệu ứng vẽ bằng code:**
  - Quầng sáng theo màu chủ đề.
  - Đá vụn trôi bên cạnh.
  - Chim bay quanh Hạ Giới, sao lấp lánh quanh Thiên Giới, tàn lửa bốc lên từ Địa Ngục.
- **Chọn đảo:** đảo được chọn to lên và sáng hơn, bảng tên chuyển sang màu vàng.
- **Realm bị khóa:** đảo bị giảm màu và có ổ khóa giữa đảo. Bảng tên cũng có khóa.

Ảnh chụp: `docs/screenshots/realm_map.png` (máy tính bảng), `docs/screenshots/realm_map_phone.png` (điện thoại 2400×1080).

## Thêm realm mới

1. Vẽ `art/island_<theme>.svg` trên khung 1000×800, cùng vị trí mặt trên đảo như các đảo có sẵn.
2. Chạy `python tools/build_art.py world`.
3. Thêm giá trị mới vào `RealmTheme`. Thêm độ cao, biểu tượng và màu nhấn trong `realm_select_screen.dart`, và hiệu ứng trong `IslandFxPainter`.
4. Thêm realm vào `realms.json`.
